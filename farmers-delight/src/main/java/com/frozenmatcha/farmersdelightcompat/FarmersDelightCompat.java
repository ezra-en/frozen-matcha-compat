package com.frozenmatcha.farmersdelightcompat;

import net.fabricmc.api.ModInitializer;
import net.fabricmc.fabric.api.resource.v1.ResourceLoader;
import net.fabricmc.fabric.api.resource.v1.pack.PackActivationType;
import net.fabricmc.loader.api.FabricLoader;
import net.fabricmc.loader.api.ModContainer;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.Identifier;

/** Registers the embedded data pack (pack/ in this repo) as an always-enabled built-in pack. */
public class FarmersDelightCompat implements ModInitializer {
    public static final String MOD_ID = "frozen-matcha-farmers-delight-compat";
    public static final String PACK_ID = "farmers_delight_compat";

    @Override
    public void onInitialize() {
        ModContainer container = FabricLoader.getInstance().getModContainer(MOD_ID).orElseThrow();
        ResourceLoader.registerBuiltinPack(
            Identifier.fromNamespaceAndPath(MOD_ID, PACK_ID),
            container,
            Component.literal("Frozen Matcha x Farmer's Delight compat"),
            PackActivationType.ALWAYS_ENABLED
        );
    }
}
