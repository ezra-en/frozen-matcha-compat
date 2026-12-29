package com.fmf.matchasdelighthandson.mixin;

import com.mojang.blaze3d.vertex.PoseStack;
import com.pockyl.diegesis.api.client.DiegesisClient;
import com.pockyl.diegesis.api.client.NodePainter;
import com.pockyl.diegesis.api.client.SceneBuffers;
import com.pockyl.diegesis.impl.client.render.SceneDraw;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.texture.OverlayTexture;
import net.minecraft.world.item.ItemDisplayContext;
import net.minecraft.world.item.ItemStack;

final class PreviewStackPainter implements NodePainter {
    private final ItemStack stack;

    PreviewStackPainter(ItemStack stack) {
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
