package com.fmf.vanillarefresh;

import net.fabricmc.api.ModInitializer;
import net.fabricmc.fabric.api.resource.v1.ResourceLoader;
import net.fabricmc.fabric.api.resource.v1.pack.PackActivationType;
import net.fabricmc.loader.api.FabricLoader;
import net.fabricmc.loader.api.ModContainer;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.Identifier;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Registers the embedded data pack ({@code resourcepacks/vanilla_refresh_compat} in this jar) as an
 * always-enabled built-in pack. The pack carries fixed copies of Vanilla Refresh's 26.3 craft
 * advancements (recipe_crafted references to recipes that Matcha's pack filter removes stripped out)
 * plus a pack filter that hides the craft advancements which would be left with no criteria at all.
 */
public class VanillaRefreshCompat implements ModInitializer {
    public static final String MOD_ID = "fmf-vanilla-refresh-compat";
    /** Directory of the pack inside the jar ({@code resourcepacks/<PACK_ID>}). */
    public static final String PACK_ID = "vanilla_refresh_compat";

    /**
     * Id of the registered built-in pack ({@code mr_vanilla_refresh:vanilla_refresh_compat}).
     *
     * <p>Pack priority in Minecraft is positional: {@code PackRepository.rebuildSelected} keeps packs
     * explicitly listed by the world in their listed order and then appends every other required pack
     * in ascending pack-id order (available packs are held in a {@code TreeMap}), and
     * {@code MultiPackResourceManager} lets the last (highest) pack win while each pack's filter only
     * blocks packs below it. Vanilla Refresh's own mod pack has id {@code mr_vanilla_refresh}, so this
     * pack is deliberately named under that namespace: {@code mr_vanilla_refresh <
     * mr_vanilla_refresh:vanilla_refresh_compat} sorts directly after Vanilla Refresh whichever
     * ordering scheme applies, so our files override Vanilla Refresh's and our filter hides its files.
     */
    public static final Identifier PACK_IDENTIFIER = Identifier.fromNamespaceAndPath("mr_vanilla_refresh", PACK_ID);

    private static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

    @Override
    public void onInitialize() {
        ModContainer container = FabricLoader.getInstance().getModContainer(MOD_ID).orElseThrow();
        // The 4-argument overload resolves the pack from "resourcepacks/" + PACK_IDENTIFIER.getPath().
        boolean registered = ResourceLoader.registerBuiltinPack(
            PACK_IDENTIFIER,
            container,
            Component.literal("FMF: Vanilla Refresh"),
            PackActivationType.ALWAYS_ENABLED
        );
        if (registered) {
            LOGGER.info("Registered built-in data pack {} (resourcepacks/{})", PACK_IDENTIFIER, PACK_ID);
        } else {
            LOGGER.warn("Could not register built-in data pack {}: resourcepacks/{} was not found or has no data", PACK_IDENTIFIER, PACK_ID);
        }
    }
}
