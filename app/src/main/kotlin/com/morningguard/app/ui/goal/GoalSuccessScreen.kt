package com.morningguard.app.ui.goal

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.draw.clip
import com.morningguard.app.ui.components.Sunrise
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Notifications
import androidx.compose.material3.Button
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.morningguard.app.R

@Composable
fun GoalSuccessScreen(
    heldCount: Int,
    onViewDigest: () -> Unit,
    onGoHome: () -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .safeDrawingPadding()
            .verticalScroll(rememberScrollState())
            .padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(24.dp, Alignment.CenterVertically),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Column(Modifier.clip(RoundedCornerShape(24.dp)), horizontalAlignment = Alignment.CenterHorizontally) {
            Sunrise()
        }
        Text(
            "Morning goal complete",
            color = MaterialTheme.colorScheme.primary,
            style = MaterialTheme.typography.headlineMedium,
            textAlign = TextAlign.Center,
        )
        Text(
            if (heldCount > 0) {
                if (heldCount == 1) "Guard unlocked. One notification is ready to read."
                else "Guard unlocked. $heldCount notifications are ready to read."
            } else {
                "Notifications are flowing again. Your digest is empty."
            },
            style = MaterialTheme.typography.bodyLarge,
            textAlign = TextAlign.Center,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        if (heldCount > 0) {
            Button(onClick = onViewDigest, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp)) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        Icons.Outlined.Notifications,
                        contentDescription = null,
                    )
                    Text(stringResource(R.string.view_digest))
                }
            }
        }
        OutlinedButton(onClick = onGoHome, modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp)) {
            Text(if (heldCount > 0) "Back to home" else "Done")
        }
    }
}
