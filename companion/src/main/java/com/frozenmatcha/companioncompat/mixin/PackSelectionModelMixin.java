package com.frozenmatcha.companioncompat.mixin;

import net.minecraft.client.gui.screens.packs.PackSelectionModel;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import java.util.stream.Stream;

/**
 * Frozen Matcha x Matcha Flavoured Companion 1.5.6 compat.
 *
 * Companion registers hundreds of tiny built-in packs (matcha_flavoured_companion:profile_*)
 * so its own config screen can toggle individual visual layers. They are managed by Companion,
 * but they all show up in the vanilla resource pack selection screen once the current profile
 * is selected. Hide them from the visible entries while leaving them in PackSelectionModel's
 * selected list, so they stay active and are still committed/kept selected on Done.
 */
@Mixin(PackSelectionModel.class)
public abstract class PackSelectionModelMixin {
    private static final String FMF_COMPANION_PACK_PREFIX = "matcha_flavoured_companion:";

    @Inject(method = "getSelected", at = @At("RETURN"), cancellable = true)
    private void fmf$hideCompanionPacksSelected(CallbackInfoReturnable<Stream<PackSelectionModel.Entry>> cir) {
        Stream<PackSelectionModel.Entry> original = cir.getReturnValue();
        if (original == null) return;
        cir.setReturnValue(original.filter(entry -> !fmf$isHiddenCompanionPack(entry)));
    }

    @Inject(method = "getUnselected", at = @At("RETURN"), cancellable = true)
    private void fmf$hideCompanionPacksUnselected(CallbackInfoReturnable<Stream<PackSelectionModel.Entry>> cir) {
        Stream<PackSelectionModel.Entry> original = cir.getReturnValue();
        if (original == null) return;
        cir.setReturnValue(original.filter(entry -> !fmf$isHiddenCompanionPack(entry)));
    }

    private static boolean fmf$isHiddenCompanionPack(PackSelectionModel.Entry entry) {
        try {
            String id = entry.getId();
            return id != null && id.startsWith(FMF_COMPANION_PACK_PREFIX);
        } catch (Throwable t) {
            return false;
        }
    }
}
