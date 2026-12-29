package com.frozenmatcha.companioncompat.mixin;

import io.github.thetechpro.matchacompanion.compat.MatchaDetectionRules;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import java.util.Locale;

/**
 * Frozen Matcha x Matcha Flavoured Companion 1.5.6 compat.
 *
 * Companion's stock detection only accepts Matcha 1.12.7-beta on 26.3 and a 36-enchantment
 * world signature, while Frozen Matcha is based on 1.12.10 (34 enchantments). If stock detection
 * found no profile but the world/mod is Matcha content on 26.3, select Companion's "current"
 * (26.3) profile so its visuals, catalogue and JEI layers work with the fork.
 */
@Mixin(targets = "io.github.thetechpro.matchacompanion.compat.MatchaDetectionRules")
public abstract class MatchaDetectionRulesMixin {
    private static final Logger FROZEN_MATCHA_LOG = LoggerFactory.getLogger("frozen-matcha-companion-compat");

    @Inject(method = "select", at = @At("RETURN"), cancellable = true)
    private static void frozenMatcha$acceptFork(String mcVersion, String datapackDescription, MatchaDetectionRules.Profile worldSignatureMatch, boolean worldHasMatchaEnchants, String installedModVersion, CallbackInfoReturnable<MatchaDetectionRules.Selection> cir) {
        try {
            MatchaDetectionRules.Selection selection = cir.getReturnValue();
            if (selection == null || selection.profile() != null) return;
            if (mcVersion == null || !mcVersion.startsWith("26.3")) return;

            boolean hasMatchaContent = worldHasMatchaEnchants
                || (installedModVersion != null && !installedModVersion.isEmpty())
                || (datapackDescription != null && datapackDescription.toLowerCase(Locale.ROOT).contains("matcha"));
            if (!hasMatchaContent) return;

            MatchaDetectionRules.Profile current = null;
            if (MatchaDetectionRules.PROFILES != null) {
                for (MatchaDetectionRules.Profile profile : MatchaDetectionRules.PROFILES) {
                    if ("current".equals(profile.id()) && "26.3".equals(profile.minecraft())) {
                        current = profile;
                        break;
                    }
                }
            }
            if (current == null) return;

            cir.setReturnValue(new MatchaDetectionRules.Selection(
                current,
                "frozen-matcha-compat",
                "Frozen Matcha 1.12.10 (compat shim)"
            ));
            FROZEN_MATCHA_LOG.info("Frozen Matcha content detected; selecting Companion profile '{}'", current.id());
        } catch (Throwable t) {
            FROZEN_MATCHA_LOG.warn("Frozen Matcha compat: Companion detection override failed (ignored)", t);
        }
    }
}
