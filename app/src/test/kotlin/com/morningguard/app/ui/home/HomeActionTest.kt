package com.morningguard.app.ui.home

import com.morningguard.domain.gate.GateEvaluation
import com.morningguard.domain.gate.GateState
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class HomeActionTest {
    private val morning = GateEvaluation(GateState.LOCKED, "2026-12-19", "morning_window")

    @Test fun lockedMorningAlwaysOffersGoal() {
        for (count in listOf(0, 1, 50)) {
            assertEquals(HomeAction.START_GOAL, homeAction(morning, count, false))
        }
    }

    @Test fun completingGoalReplacesGoalWithDigestOnlyWhenNeeded() {
        val open = morning.copy(state = GateState.UNLOCKED, reason = "goal_complete")
        assertEquals(HomeAction.VIEW_DIGEST, homeAction(open, 3, false))
        assertNull(homeAction(open, 0, false))
    }

    @Test fun heldAlertsRemainReachableAfterWindowAndBypass() {
        val outside = morning.copy(state = GateState.INACTIVE, reason = "outside_window")
        val bypass = morning.copy(state = GateState.UNLOCKED, reason = "emergency_bypass")
        assertEquals(HomeAction.VIEW_DIGEST, homeAction(outside, 1, false))
        assertEquals(HomeAction.VIEW_DIGEST, homeAction(bypass, 1, false))
    }

    @Test fun peaceBreakUsesDedicatedControls() {
        assertNull(homeAction(morning.copy(reason = "peace_session"), 2, true))
    }
}
