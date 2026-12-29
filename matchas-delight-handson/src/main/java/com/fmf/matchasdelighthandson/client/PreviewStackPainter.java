package com.fmf.matchasdelighthandson.client;

import com.mojang.blaze3d.vertex.PoseStack;
import com.pockyl.diegesis.api.client.DiegesisClient;
import com.pockyl.diegesis.api.client.NodePainter;
import com.pockyl.diegesis.api.client.SceneBuffers;
import com.pockyl.diegesis.impl.client.render.SceneDraw;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.texture.OverlayTexture;
import net.minecraft.world.item.ItemDisplayContext;
import net.minecraft.world.item.ItemStack;

/**
 * Paints the full cooking-pot preview ItemStack (including its item_model component)
 * using Diegesis's normal item render path, instead of Visual.ofItem(item) which drops components.
 *
 * NOTE: kept OUT of the mixin package: Mixin refuses to load non-mixin classes from its package.
 */
public final class PreviewStackPainter implements NodePainter {
    private final ItemStack stack;

    public PreviewStackPainter(ItemStack stack) {
        this.stack = stack;
    }

    @Override
    public void paint(PoseStack poseStack, SceneBuffers buffers, int light) {
        Minecraft minecraft = Minecraft.getInstance();
        if (minecraft.level == null) return;
        poseStack.pushPose();
        poseStack.translate(0.0F, 0.0F, 0.0F);
        poseStack.scale(16.0F, 16.0F, 16.0F);
        SceneDraw.item(stack, ItemDisplayContext.FIXED, light, OverlayTexture.NO_OVERLAY, poseStack, DiegesisClient.items(buffers), minecraft.level, 0);
        poseStack.popPose();
    }
}
