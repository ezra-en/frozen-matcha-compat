package com.frozenmatcha.companioncompat.packedpacks.mixin;

import io.github.fishstiz.packed_packs.gui.states.ProfileSelection;
import io.github.fishstiz.packed_packs.gui.states.Query;
import io.github.fishstiz.packed_packs.pack.PackNode;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import java.util.ArrayList;
import java.util.List;

/**
 * Frozen Matcha x Matcha Flavoured Companion 1.5.6 compat, optional Packed Packs 2.5.0 integration.
 *
 * Packed Packs replaces the vanilla resource-pack screen and builds its own list from
 * PackNodeRepository, so filtering vanilla PackSelectionModel.getSelected/getUnselected is not
 * enough there. PackListState.processQuery computes the *visible* list (visiblePacks); the full
 * packs list (used for selection and commit) is left untouched, so Companion's built-in
 * matcha_flavoured_companion:profile_* layers stay enabled while being hidden from the UI.
 */
@Mixin(targets = "io.github.fishstiz.packed_packs.gui.states.PackListState")
public abstract class PackedPacksPackListStateMixin {
    private static final String FMF_COMPANION_PACK_PREFIX = "matcha_flavoured_companion:";

    @Inject(method = "processQuery", at = @At("RETURN"), cancellable = true)
    private static void fmf$hideCompanionPacks(List<PackNode> packs, Query query, ProfileSelection profileSelection, boolean skipHidden, CallbackInfoReturnable<List<PackNode>> cir) {
        try {
            List<PackNode> original = cir.getReturnValue();
            if (original == null || original.isEmpty()) return;
            List<PackNode> filtered = new ArrayList<>(original.size());
            for (PackNode node : original) {
                if (node == null) continue;
                String id;
                try {
                    id = node.id();
                } catch (Throwable t) {
                    filtered.add(node);
                    continue;
                }
                if (id == null || !id.startsWith(FMF_COMPANION_PACK_PREFIX)) {
                    filtered.add(node);
                }
            }
            cir.setReturnValue(filtered);
        } catch (Throwable t) {
            // Never break Packed Packs' screen if its internals change.
        }
    }
}
