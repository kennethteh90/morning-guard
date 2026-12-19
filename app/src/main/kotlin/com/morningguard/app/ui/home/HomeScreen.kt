package com.morningguard.app.ui.home

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.wrapContentWidth
import androidx.compose.ui.semantics.heading
import com.morningguard.app.ui.components.Sunrise
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.draw.clip
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowRight
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.outlined.AccountCircle
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.Apps
import androidx.compose.material.icons.outlined.AutoStories
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material.icons.outlined.BookmarkBorder
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.Key
import androidx.compose.material.icons.outlined.Notifications
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material.icons.outlined.Timer
import androidx.compose.material.icons.outlined.WbSunny
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.LifecycleResumeEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.morningguard.app.R
import com.morningguard.app.demo.DemoSession
import com.morningguard.app.platform.PresenterMode
import com.morningguard.data.auth.AuthState
import com.morningguard.domain.gate.GateEvaluation
import com.morningguard.domain.gate.GateState
import com.morningguard.domain.gate.PeaceBreakPolicy

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(
    onOpenGoal: () -> Unit,
    onOpenDigest: () -> Unit,
    onOpenSettings: () -> Unit,
    onOpenBypass: () -> Unit,
    onOpenEmergency: () -> Unit,
    onOpenAuth: () -> Unit,
    onOpenStats: () -> Unit,
    onOpenHighlights: () -> Unit,
    onOpenBibleReader: () -> Unit,
    viewModel: HomeViewModel = hiltViewModel(),
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    val signInMessage by viewModel.magicLinkSignInMessage.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val snackbarHostState = remember { SnackbarHostState() }
    val signedIn = state.authState is AuthState.SignedIn

    LaunchedEffect(signInMessage) {
        val message = signInMessage ?: return@LaunchedEffect
        snackbarHostState.showSnackbar(message)
        viewModel.clearMagicLinkSignInMessage()
    }

    LifecycleResumeEffect(Unit) {
        viewModel.onHomeResumed()
        onPauseOrDispose { }
    }

    Scaffold(
        snackbarHost = { SnackbarHost(snackbarHostState) },
        topBar = {
            TopAppBar(
                title = { Text("Morning Guard") },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.background,
                ),
                actions = {
                    if (PresenterMode.demoApp) {
                        TextButton(onClick = { DemoSession.returnToPresenterHub?.invoke() }) {
                            Text("Demo")
                        }
                    }
                    IconButton(onClick = onOpenSettings) {
                        Icon(Icons.Outlined.Settings, contentDescription = "Settings")
                    }
                    IconButton(onClick = onOpenAuth) {
                        Icon(
                            imageVector = if (signedIn) {
                                Icons.Filled.AccountCircle
                            } else {
                                Icons.Outlined.AccountCircle
                            },
                            contentDescription = if (signedIn) {
                                "Account — signed in"
                            } else {
                                "Account — sign in"
                            },
                            tint = if (signedIn) {
                                MaterialTheme.colorScheme.primary
                            } else {
                                MaterialTheme.colorScheme.onSurfaceVariant
                            },
                        )
                    }
                },
            )
        },
        containerColor = MaterialTheme.colorScheme.background,
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .wrapContentWidth(Alignment.CenterHorizontally)
                .widthIn(max = 640.dp)
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            GateStatusCard(
                gate = state.gate,
                heldCount = state.digest.count,
                peaceActive = state.peaceSessionUntilEpochMs != null,
                accessGranted = state.notificationAccessGranted,
                onOpenGoal = onOpenGoal,
                onOpenDigest = onOpenDigest,
            )

            if (state.gate != null && !state.notificationAccessGranted) {
                val accessTitle = stringResource(R.string.a11y_notification_access_title)
                val accessBody = stringResource(R.string.a11y_notification_access_body)
                val accessFix = stringResource(R.string.a11y_notification_access_fix)
                Card(
                    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.errorContainer),
                    modifier = Modifier
                        .fillMaxWidth()
                        .semantics(mergeDescendants = true) {
                            contentDescription = "$accessTitle. $accessBody"
                        },
                ) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("Notification access needed", style = MaterialTheme.typography.titleLarge)
                        Text(
                            "Morning Guard can't hold notifications until listener access is on.",
                            style = MaterialTheme.typography.bodyMedium,
                        )
                        Button(
                            onClick = { viewModel.openNotificationAccess(context) },
                            modifier = Modifier.semantics { contentDescription = accessFix },
                        ) {
                            Text("Fix in settings")
                        }
                    }
                }
            }

            val peaceActive = state.peaceSessionUntilEpochMs != null
            val digestCount = state.digest.count
            val showEmergencyBypass =
                state.gate?.state == GateState.LOCKED && state.gate?.reason == "morning_window"

            if (peaceActive) {
                val remainingMin = ((state.peaceSessionUntilEpochMs!! - System.currentTimeMillis()) / 60_000)
                    .coerceAtLeast(1)
                Text(
                    "About $remainingMin min left in your peace break",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Button(
                    onClick = onOpenDigest,
                    enabled = state.notificationAccessGranted,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Icon(Icons.Outlined.Notifications, contentDescription = stringResource(R.string.a11y_home_view_digest))
                        Text(
                            if (digestCount > 0) {
                                "${stringResource(R.string.view_digest)} ($digestCount)"
                            } else {
                                stringResource(R.string.view_digest)
                            },
                        )
                    }
                }
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    OutlinedButton(
                        onClick = { viewModel.endPeaceSession() },
                        modifier = Modifier.weight(1f),
                        border = BorderStroke(1.dp, MaterialTheme.colorScheme.error),
                        colors = ButtonDefaults.outlinedButtonColors(
                            contentColor = MaterialTheme.colorScheme.error,
                        ),
                    ) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(Icons.Outlined.Close, contentDescription = stringResource(R.string.a11y_home_peace_end))
                            Text("End")
                        }
                    }
                    OutlinedButton(
                        onClick = { viewModel.startOrExtendPeaceSession() },
                        modifier = Modifier.weight(1f),
                    ) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(Icons.Outlined.Add, contentDescription = stringResource(R.string.a11y_home_peace_extend))
                            Text("Extend")
                        }
                    }
                }
            } else {
                val gate = state.gate
                if (gate != null && PeaceBreakPolicy.canOfferPeaceBreak(gate, peaceActive)) {
                    OutlinedButton(
                        onClick = { viewModel.startOrExtendPeaceSession() },
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(Icons.Outlined.Timer, contentDescription = stringResource(R.string.a11y_home_peace_start))
                            Text("Start peace break (1 hour)")
                        }
                    }
                }
            }

            OutlinedButton(onClick = onOpenBibleReader, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp)) {
                Row(
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(Icons.Outlined.AutoStories, contentDescription = stringResource(R.string.a11y_home_read_bible))
                    Text(if (showEmergencyBypass) "Read Bible separately" else "Read Bible")
                }
            }

            Card(
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(20.dp),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
            ) {
                Column(modifier = Modifier.fillMaxWidth()) {
                    HomeNavRow(
                        icon = Icons.Outlined.BarChart,
                        label = "Streak & stats",
                        onClick = onOpenStats,
                    )
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    HomeNavRow(
                        icon = Icons.Outlined.BookmarkBorder,
                        label = "Saved highlights",
                        onClick = onOpenHighlights,
                    )
                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    HomeNavRow(
                        icon = Icons.Outlined.Apps,
                        label = "Bypass apps",
                        onClick = onOpenBypass,
                    )
                }
            }

            if (showEmergencyBypass) {
                TextButton(
                    onClick = onOpenEmergency,
                    modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                    colors = ButtonDefaults.textButtonColors(contentColor = MaterialTheme.colorScheme.error),
                ) {
                    Icon(Icons.Outlined.Key, contentDescription = null)
                    Text("Emergency bypass", modifier = Modifier.padding(start = 8.dp))
                }
                Text(
                    "Unlocks notifications for about an hour in an emergency.",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
    }
}

@Composable
private fun GateStatusCard(
    gate: GateEvaluation?,
    heldCount: Int,
    peaceActive: Boolean,
    accessGranted: Boolean,
    onOpenGoal: () -> Unit,
    onOpenDigest: () -> Unit,
) {
    if (gate == null) {
        GateStatusLoadingCard()
        return
    }
    val action = homeAction(gate, heldCount, peaceActive)
    val locked = action == HomeAction.START_GOAL
    val title = when {
        peaceActive -> "Peace break"
        locked -> "Morning Guard is on"
        gate.state == GateState.UNLOCKED -> "Guard unlocked"
        else -> "Guard resting"
    }
    val subtitle = when {
        peaceActive && !accessGranted -> "Turn on notification access to hold new alerts."
        peaceActive -> "Your digest is available throughout your break."
        locked -> "Finish your goal to unlock your digest."
        gate.state == GateState.UNLOCKED -> friendlyReason(gate.reason)
        else -> "Outside your morning window."
    }
    val count = when (heldCount) {
        0 -> "No notifications held"
        1 -> "1 notification in your digest"
        else -> "$heldCount notifications in your digest"
    }
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(24.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.55f)),
    ) {
        Sunrise()
        Column(Modifier.padding(20.dp), Arrangement.spacedBy(6.dp)) {
            Text(
                title,
                style = MaterialTheme.typography.headlineMedium,
                color = MaterialTheme.colorScheme.primary,
                modifier = Modifier.semantics { heading() },
            )
            Text(subtitle, style = MaterialTheme.typography.bodyMedium)
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                Icon(Icons.Outlined.Notifications, contentDescription = null)
                Text(count, style = MaterialTheme.typography.labelLarge)
            }
            if (action != null) {
                Button(
                    onClick = if (locked) onOpenGoal else onOpenDigest,
                    modifier = Modifier.padding(top = 8.dp).fillMaxWidth().heightIn(min = 52.dp),
                ) {
                    Icon(if (locked) Icons.Outlined.WbSunny else Icons.Outlined.Notifications, contentDescription = null)
                    Text(if (locked) "Start morning goal" else stringResource(R.string.view_digest), Modifier.padding(start = 8.dp))
                }
            }
        }
    }
}

@Composable
private fun GateStatusLoadingCard() {
    val placeholderColor = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.12f)
    val shape = RoundedCornerShape(6.dp)
    val loadingLabel = stringResource(R.string.a11y_gate_loading)
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .semantics { contentDescription = loadingLabel },
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.primaryContainer),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
    ) {
        Column(
            modifier = Modifier.padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Box(
                modifier = Modifier
                    .height(14.dp)
                    .fillMaxWidth(0.18f)
                    .clip(shape)
                    .background(placeholderColor),
            )
            Box(
                modifier = Modifier
                    .height(28.dp)
                    .fillMaxWidth(0.72f)
                    .clip(shape)
                    .background(placeholderColor),
            )
            Box(
                modifier = Modifier
                    .height(16.dp)
                    .fillMaxWidth(0.92f)
                    .clip(shape)
                    .background(placeholderColor),
            )
            Box(
                modifier = Modifier
                    .height(18.dp)
                    .fillMaxWidth(0.45f)
                    .clip(shape)
                    .background(placeholderColor),
            )
        }
    }
}

@Composable
private fun HomeNavRow(
    icon: ImageVector,
    label: String,
    onClick: () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .semantics { contentDescription = label }
            .padding(horizontal = 16.dp, vertical = 14.dp),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
        Text(label, style = MaterialTheme.typography.bodyLarge, modifier = Modifier.weight(1f))
        Icon(
            Icons.AutoMirrored.Outlined.KeyboardArrowRight,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant,
        )
    }
}

private fun friendlyReason(reason: String): String = when (reason) {
    "goal_complete" -> "You finished your morning goal."
    "emergency_bypass" -> "Emergency bypass is active."
    "peace_session" -> "Peace break is active."
    else -> reason.replace('_', ' ')
}
