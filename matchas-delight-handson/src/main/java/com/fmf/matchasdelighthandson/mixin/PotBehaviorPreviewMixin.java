package com.fmf.matchasdelighthandson.mixin;

import com.fmf.matchasdelighthandson.client.PreviewStackPainter;
import com.pockyl.diegesis.api.client.StationView;
import net.minecraft.core.component.DataComponents;
import net.minecraft.resources.Identifier;
import net.minecraft.world.item.ItemStack;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(targets = "com.pockyl.handson_delight.client.PotBehavior")
public abstract class PotBehaviorPreviewMixin {
    @Shadow private ItemStack preview;

    @Inject(method = "refresh(Lcom/pockyl/diegesis/api/client/StationView;Z)V", at = @At("TAIL"))
    private void fmf$showPreviewStack(StationView view, boolean force, CallbackInfo ci) {
        view.node("preview").ifPresent(node -> {
            node.setPainter(null);
            ItemStack stack = this.preview;
            if (stack == null || stack.isEmpty()) return;
            Identifier model = stack.get(DataComponents.ITEM_MODEL);
            Identifier plain = stack.getItem().getDefaultInstance().get(DataComponents.ITEM_MODEL);
            if (model == null || model.equals(plain)) return;
            node.setVisual(null);
            node.setPainter(new PreviewStackPainter(stack.copy()));
        });
    }
}
