package com.morningguard.app.ui.home

import com.morningguard.domain.gate.GateDigestPolicy
import com.morningguard.domain.gate.GateEvaluation
import com.morningguard.domain.gate.GateState

internal enum class HomeAction { START_GOAL, VIEW_DIGEST }

// Peace breaks have their own controls, including a shortcut for an empty digest.
internal fun homeAction(gate: GateEvaluation, heldCount: Int, peaceActive: Boolean): HomeAction? = when {
    peaceActive -> null
    gate.state == GateState.LOCKED -> HomeAction.START_GOAL
    heldCount > 0 && GateDigestPolicy.canViewDigest(gate) -> HomeAction.VIEW_DIGEST
    else -> null
}
