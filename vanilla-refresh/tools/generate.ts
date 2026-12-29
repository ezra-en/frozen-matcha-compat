// Regenerates pack/ (fixed Vanilla Refresh craft advancements + pack.mcmeta)
// for the FMF: Vanilla Refresh compat mod from a Frozen Matcha pack.mcmeta and a
// Vanilla Refresh jar/zip or extracted directory.
//
// Usage:
//   bun tools/generate.ts --vr <vanilla-refresh.jar | extracted dir>
//       [--matcha-pack <path to frozen-matcha/MF_datapack/pack.mcmeta>]
//
// How Minecraft's pack filter works (26.3, verified against the 26.3 jar):
//   * pack.mcmeta "filter.block" entries are {namespace, path} regexes.
//   * A resource is filtered when the namespace regex and the path regex both
//     FIND a match in the resource's namespace / path (java.util.regex.Pattern
//     .asPredicate(), i.e. unanchored, not glob).
//   * Paths include the file extension and directory, e.g. "recipe/mace.json".
//   * A pack's filter only applies to packs BELOW it in the pack stack; a pack's
//     own files are never filtered by its own filter.

import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { dirname, join, relative, resolve } from "path";

const log = (msg: string) => console.log("[generate] " + msg);
const fail = (msg: string): never => { console.error("[generate] ERROR: " + msg); process.exit(1); };

function parseArgs(argv: string[]): Map<string, string> {
  const out = new Map<string, string>();
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (!a.startsWith("--")) fail("Unexpected argument: " + a);
    const v = argv[i + 1];
    if (v === undefined || v.startsWith("--")) fail("Missing value for " + a);
    out.set(a.slice(2), v);
    i++;
  }
  return out;
}

const norm = (s: string) => s.split("\\").join("/");

function walk(dir: string, out: string[] = []): string[] {
  if (!existsSync(dir)) return out;
  for (const e of readdirSync(dir, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name))) {
    const p = join(dir, e.name);
    if (e.isDirectory()) walk(p, out); else out.push(p);
  }
  return out;
}

const MODULE_ROOT = resolve(import.meta.dir, "..");
const PACK_DIR = join(MODULE_ROOT, "pack");
const VR_NS = "vanilla_refresh";
const TARGET_MC = "26.3";
// Overlay directories of the Vanilla Refresh pack that are active on MC 26.3.
// (26.1 overlay has min_format 101 / max_format 9999 as well, but the 26.3
// overlay is listed after it and is the one that provides the craft advancements.)
const ACTIVE_OVERLAYS = [TARGET_MC];

const args = parseArgs(process.argv.slice(2));
const vrArg = args.get("vr") ?? fail("--vr <vanilla-refresh jar | extracted dir> is required");
const matchaPackPath = resolve(args.get("matcha-pack") ?? join(MODULE_ROOT, "..", "..", "frozen-matcha", "MF_datapack", "pack.mcmeta"));

// ---------------------------------------------------------------------------
// 1. Blocked recipe ids, evaluated the way Minecraft's pack filter does.
// ---------------------------------------------------------------------------
log("reading Matcha pack filter: " + matchaPackPath);
if (!existsSync(matchaPackPath)) fail("Matcha pack.mcmeta not found: " + matchaPackPath);
const matchaMeta = JSON.parse(readFileSync(matchaPackPath, "utf8"));
const blockEntries: { namespace: string; path: string; nsRe: RegExp; pathRe: RegExp }[] = [];
for (const b of matchaMeta.filter?.block ?? []) {
  if (typeof b.namespace !== "string" || typeof b.path !== "string") fail("Unexpected filter.block entry: " + JSON.stringify(b));
  blockEntries.push({ namespace: b.namespace, path: b.path, nsRe: new RegExp(b.namespace), pathRe: new RegExp(b.path) });
}
log("Matcha filter.block entries: " + blockEntries.length);

/** Faithful emulation of ResourceFilterSection: regex find() on namespace and path. */
function isFilteredByMatcha(namespace: string, path: string): boolean {
  return blockEntries.some((b) => b.nsRe.test(namespace) && b.pathRe.test(path));
}

/** A recipe id is blocked when Matcha's filter hides "recipe/<name>.json" in namespace minecraft. */
function isBlockedRecipeId(rawId: string): boolean {
  const id = rawId.includes(":") ? rawId : "minecraft:" + rawId;
  const [ns, path] = [id.slice(0, id.indexOf(":")), id.slice(id.indexOf(":") + 1)];
  return isFilteredByMatcha(ns, "recipe/" + path + ".json");
}

// Distinct recipe ids Matcha's filter hides (literal recipe/<name>.json entries).
const blockedIds = new Set<string>();
const literalRecipeEntries: string[] = [];
for (const b of blockEntries) {
  const m = /^recipe\/(.+)\.json$/.exec(b.path);
  if (!m) continue;
  if (!b.nsRe.test("minecraft") || b.nsRe.test("vanilla_refresh")) {
    // Only minecraft-namespace recipe entries block vanilla recipes; verify anyway.
  }
  literalRecipeEntries.push(b.path);
  if (b.nsRe.test("minecraft") && b.pathRe.test("recipe/" + m[1] + ".json")) blockedIds.add("minecraft:" + m[1]);
}
log("literal recipe/*.json filter entries: " + literalRecipeEntries.length + " (distinct recipe ids: " + blockedIds.size + ")");
// Self-check: the literal set equals the regex-filtered set for every literal id.
for (const id of blockedIds) if (!isBlockedRecipeId(id)) fail("Filter emulation mismatch for " + id);

// ---------------------------------------------------------------------------
// 2. Vanilla Refresh sources.
// ---------------------------------------------------------------------------
let vrRoot: string;
let tempDir: string | null = null;
const vrAbs = resolve(vrArg);
if (!existsSync(vrAbs)) fail("Vanilla Refresh path not found: " + vrAbs);
if (statSync(vrAbs).isDirectory()) {
  vrRoot = vrAbs;
} else {
  tempDir = mkdtempSync(join(tmpdir(), "vr-extract-"));
  log("extracting " + vrAbs + " -> " + tempDir);
  const proc = Bun.spawnSync(["tar", "-xf", vrAbs, "-C", tempDir], { stdout: "inherit", stderr: "inherit" });
  if (proc.exitCode !== 0) fail("Failed to extract " + vrAbs + " (tar exit " + proc.exitCode + ")");
  vrRoot = tempDir;
}
const cleanup = () => { if (tempDir) rmSync(tempDir, { recursive: true, force: true }); };

try {
  const vrMcmeta = JSON.parse(readFileSync(join(vrRoot, "pack.mcmeta"), "utf8"));
  log("Vanilla Refresh pack.mcmeta overlays: " + JSON.stringify(vrMcmeta.overlays?.entries ?? []));

  // Effective craft advancement files on MC 26.3: base data/ overlaid by active overlays.
  const baseCraftDir = join(vrRoot, "data", VR_NS, "advancement", "craft");
  const effective = new Map<string, string>(); // relative path under advancement/ -> source file
  for (const f of walk(baseCraftDir)) effective.set("craft/" + norm(relative(baseCraftDir, f)), f);
  for (const ov of ACTIVE_OVERLAYS) {
    const ovAdv = join(vrRoot, ov, "data", VR_NS, "advancement");
    for (const f of walk(join(ovAdv, "craft"))) effective.set("craft/" + norm(relative(join(ovAdv, "craft"), f)), f);
  }
  log("effective craft advancement files: " + effective.size + " (from " + ACTIVE_OVERLAYS.join(", ") + " overlay + base)");

  type FileStat = { file: string; criteriaBefore: number; criteriaAfter: number; refsBefore: number; refsAfter: number; removedRefs: number; droppedCriteria: number; action: "unchanged" | "fixed" | "filtered_out" };
  const stats: FileStat[] = [];
  const outputs = new Map<string, string>(); // resource path -> JSON text
  const hidden: string[] = []; // resource paths under advancement/
  let totalRefsBefore = 0, totalRefsAfter = 0, totalCriteriaBefore = 0, totalCriteriaAfter = 0;

  for (const [advRel, file] of [...effective].sort((a, b) => a[0].localeCompare(b[0]))) {
    const original = JSON.parse(readFileSync(file, "utf8"));
    if (!original.criteria || typeof original.criteria !== "object" || Array.isArray(original.criteria)) fail("No criteria object in " + file);
    const critNames = Object.keys(original.criteria);
    let refsBefore = 0, refsAfter = 0, blockedRefs = 0;
    const dropped = new Set<string>();
    const newCriteria: Record<string, any> = {};

    for (const name of critNames) {
      const crit = original.criteria[name];
      let keep = true;
      if (crit && crit.trigger === "minecraft:recipe_crafted" && crit.conditions && crit.conditions.recipes !== undefined) {
        const r = crit.conditions.recipes;
        if (typeof r === "string") {
          refsBefore++;
          if (isBlockedRecipeId(r)) { blockedRefs++; keep = false; } else refsAfter++;
        } else if (Array.isArray(r)) {
          const kept = r.filter((id: unknown) => {
            if (typeof id !== "string") fail("Non-string recipe id in " + file + " criterion " + name);
            if (isBlockedRecipeId(id)) { blockedRefs++; return false; }
            return true;
          });
          refsBefore += r.length;
          refsAfter += kept.length;
          if (kept.length === 0) keep = false;
          else if (kept.length !== r.length) crit.conditions.recipes = kept;
        } else {
          fail("Unexpected conditions.recipes type in " + file + " criterion " + name);
        }
      }
      if (keep) newCriteria[name] = crit; else dropped.add(name);
    }

    const criteriaAfter = Object.keys(newCriteria).length;
    let action: FileStat["action"] = "unchanged";
    if (dropped.size > 0) {
      if (criteriaAfter === 0) {
        action = "filtered_out";
        hidden.push("advancement/" + advRel);
      } else {
        action = "fixed";
        // Remove dropped criteria names from requirements groups; drop empty groups.
        if (original.requirements !== undefined) {
          if (!Array.isArray(original.requirements)) fail("Unexpected requirements in " + file);
          const newReq: string[][] = [];
          for (const group of original.requirements) {
            if (!Array.isArray(group)) fail("Unexpected requirements group in " + file);
            const kept = group.filter((n: string) => !dropped.has(n));
            for (const n of kept) if (!(n in newCriteria)) fail("requirements references missing criterion " + n + " in " + file);
            if (kept.length > 0) newReq.push(kept);
          }
          if (newReq.length === 0) fail("All requirements groups became empty in " + file);
          // Every remaining criterion must still be reachable from requirements
          // (otherwise the advancement could never complete).
          const reachable = new Set(newReq.flat());
          for (const n of Object.keys(newCriteria)) if (!reachable.has(n)) fail("Criterion " + n + " no longer referenced by requirements in " + file);
          original.requirements = newReq;
        }
        original.criteria = newCriteria;
        outputs.set("data/" + VR_NS + "/advancement/" + advRel, JSON.stringify(original, null, 2) + "\n");
      }
    }
    totalRefsBefore += refsBefore; totalRefsAfter += refsAfter;
    totalCriteriaBefore += critNames.length; totalCriteriaAfter += criteriaAfter;
    stats.push({ file: advRel, criteriaBefore: critNames.length, criteriaAfter, refsBefore, refsAfter, removedRefs: blockedRefs, droppedCriteria: dropped.size, action });
  }

  // -------------------------------------------------------------------------
  // 3. Write pack/.
  // -------------------------------------------------------------------------
  log("writing pack files to " + PACK_DIR);
  rmSync(join(PACK_DIR, "data"), { recursive: true, force: true });
  for (const [rel, text] of [...outputs].sort((a, b) => a[0].localeCompare(b[0]))) {
    const dest = join(PACK_DIR, ...rel.split("/"));
    mkdirSync(dirname(dest), { recursive: true });
    writeFileSync(dest, text, "utf8");
  }

  const hiddenFilter = hidden.map((p) => ({ namespace: VR_NS, path: p.replace(/\./g, "\\.") }));
  const mcmeta = {
    pack: {
      min_format: [121, 0],
      max_format: [121, 0],
      description: "Frozen Matcha (FMF) x Vanilla Refresh 1.4.33 compat overlay for MC 26.3: strips recipe_crafted references to the vanilla recipes that Matcha's pack filter removes, and hides craft advancements that would otherwise be left empty.",
    },
    filter: { block: hiddenFilter },
  };
  writeFileSync(join(PACK_DIR, "pack.mcmeta"), JSON.stringify(mcmeta, null, 2) + "\n", "utf8");

  // -------------------------------------------------------------------------
  // 4. Validate generated pack.
  // -------------------------------------------------------------------------
  log("validating generated pack");
  const genMeta = JSON.parse(readFileSync(join(PACK_DIR, "pack.mcmeta"), "utf8"));
  const genFilters = (genMeta.filter?.block ?? []).map((b: any) => ({ nsRe: new RegExp(b.namespace), pathRe: new RegExp(b.path) }));
  for (const p of hidden) {
    if (!genFilters.some((f: any) => f.nsRe.test(VR_NS) && f.pathRe.test(p))) fail("Hidden file not matched by own filter: " + p);
  }
  for (const rel of outputs.keys()) {
    const pathInNs = rel.slice(("data/" + VR_NS + "/").length);
    if (genFilters.some((f: any) => f.nsRe.test(VR_NS) && f.pathRe.test(pathInNs))) fail("Own filter would match a shipped file: " + pathInNs);
  }
  let checkedRefs = 0;
  for (const [rel, text] of outputs) {
    const j = JSON.parse(text);
    const names = Object.keys(j.criteria);
    if (names.length === 0) fail("Empty criteria shipped: " + rel);
    if (j.requirements !== undefined) {
      const reach = new Set<string>(j.requirements.flat());
      if (j.requirements.length === 0 || j.requirements.some((g: any[]) => g.length === 0)) fail("Empty requirements in " + rel);
      for (const n of names) if (!reach.has(n)) fail("Criterion not in requirements: " + rel + "#" + n);
      for (const n of reach) if (!names.includes(n)) fail("requirements names missing criterion: " + rel + "#" + n);
    }
    for (const [cname, crit] of Object.entries<any>(j.criteria)) {
      if (crit.trigger === "minecraft:recipe_crafted" && crit.conditions?.recipes !== undefined) {
        const ids = Array.isArray(crit.conditions.recipes) ? crit.conditions.recipes : [crit.conditions.recipes];
        if (ids.length === 0) fail("Empty recipes list left in " + rel + "#" + cname);
        for (const id of ids) {
          checkedRefs++;
          if (isBlockedRecipeId(id)) fail("Blocked recipe still referenced: " + rel + "#" + cname + " -> " + id);
        }
      }
    }
  }

  // -------------------------------------------------------------------------
  // 5. Report.
  // -------------------------------------------------------------------------
  const fixed = stats.filter((s) => s.action === "fixed");
  const filteredOut = stats.filter((s) => s.action === "filtered_out");
  console.log("");
  console.log("Per-file result (effective MC 26.3 craft advancements):");
  for (const s of stats) {
    if (s.action === "unchanged") continue;
    console.log("  [" + s.action.padEnd(12) + "] " + s.file.padEnd(42) + " criteria " + String(s.criteriaBefore).padStart(4) + " -> " + String(s.criteriaAfter).padStart(4) + "   blocked refs removed " + String(s.removedRefs).padStart(3) + "   refs left " + s.refsAfter);
  }
  console.log("");
  console.log("Blocked vanilla recipe ids in Matcha filter (literal entries / distinct ids): " + literalRecipeEntries.length + " / " + blockedIds.size);
  console.log("Craft advancement files in effective 26.3 view: " + stats.length);
  console.log("Files modified (fixed): " + fixed.length);
  console.log("Files hidden via pack filter (all criteria blocked): " + filteredOut.length + " [" + filteredOut.map((s) => s.file).join(", ") + "]");
  console.log("Criteria: " + totalCriteriaBefore + " before -> " + totalCriteriaAfter + " after (" + (totalCriteriaBefore - totalCriteriaAfter) + " removed)");
  console.log("Files in modified/hidden set: " + (fixed.length + filteredOut.length) + " / " + stats.length);
  console.log("Recipe references in those files: " + totalRefsBefore + " before -> " + totalRefsAfter + " after (" + (totalRefsBefore - totalRefsAfter) + " blocked references removed)");
  console.log("Shipped files: " + outputs.size + "; validated recipe_crafted refs in shipped files: " + checkedRefs + "; blocked refs remaining: 0");
  console.log("Filter entries written: " + hiddenFilter.length);
  log("done");
} finally {
  cleanup();
}
