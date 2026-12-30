package com.fmf.icysbetterhorses;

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
 * Registers the embedded data pack ({@code resourcepacks/icys_better_horses_compat} in this jar)
 * as an always-enabled built-in pack. The pack overrides Icy's Better Horses' horse medkit recipe
 * so it uses Matcha's Baked Golden Apple ({@code minecraft:glistering_melon_slice}, baked from a
 * Golden Apple in the Oven) instead of a Potion of Regeneration, which is unobtainable in Frozen
 * Matcha because Raw Estus (blaze powder) cannot be kept in survival inventory.
 */
public class IcysBetterHorsesCompat implements ModInitializer {
    public static final String MOD_ID = "fmf-icys-better-horses-compat";
    /** Directory of the pack inside the jar ({@code resourcepacks/<PACK_ID>}). */
    public static final String PACK_ID = "icys_better_horses_compat";

    /**
     * Registered under the {@code icys-better-horses} namespace so it sorts after Icy's own mod
     * data pack and wins on the same recipe path.
     */
    public static final Identifier PACK_IDENTIFIER = Identifier.fromNamespaceAndPath("icys-better-horses", PACK_ID);

    private static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

    @Override
    public void onInitialize() {
        ModContainer container = FabricLoader.getInstance().getModContainer(MOD_ID).orElseThrow();
        boolean registered = ResourceLoader.registerBuiltinPack(
            PACK_IDENTIFIER,
            container,
            Component.literal("FMF: Icy's Better Horses"),
            PackActivationType.ALWAYS_ENABLED
        );
        if (registered) {
            LOGGER.info("Registered built-in data pack {} (resourcepacks/{})", PACK_IDENTIFIER, PACK_ID);
        } else {
            LOGGER.warn("Could not register built-in data pack {}: resourcepacks/{} was not found or has no data", PACK_IDENTIFIER, PACK_ID);
        }
    }
}
