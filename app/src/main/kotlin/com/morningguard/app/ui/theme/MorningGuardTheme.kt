package com.morningguard.app.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.SideEffect
import androidx.compose.ui.platform.LocalView
import androidx.core.view.WindowCompat
import android.app.Activity
import androidx.compose.ui.graphics.Color

private val Forest = Color(0xFF1B4332)
private val ForestLight = Color(0xFF2D6A4F)
private val Mint = Color(0xFF95D5B2)
private val Cream = Color(0xFFF7F8F3)
private val Dawn = Color(0xFFD8F3DC)

private val LightColors = lightColorScheme(
    primary = Forest,
    onPrimary = Color.White,
    primaryContainer = Dawn,
    onPrimaryContainer = Forest,
    surfaceContainerLow = Color(0xFFEEF2EB),
    surfaceContainer = Color(0xFFE7EDE5),
    surfaceContainerHigh = Color(0xFFE1E8DF),
    surfaceContainerHighest = Color(0xFFDBE5DB),
    outlineVariant = Color(0xFFC4CFC5),
    secondaryContainer = Color(0xFFE2EFE5),
    onSecondaryContainer = Forest,
    secondary = ForestLight,
    onSecondary = Color.White,
    tertiary = Mint,
    background = Cream,
    onBackground = Color(0xFF1A1C1E),
    surface = Color.White,
    onSurface = Color(0xFF1A1C1E),
    surfaceVariant = Dawn,
    onSurfaceVariant = Color(0xFF414941),
)

private val DarkColors = darkColorScheme(
    primary = Mint,
    onPrimary = Forest,
    primaryContainer = ForestLight,
    onPrimaryContainer = Dawn,
    surfaceContainerLow = Color(0xFF1A231E),
    surfaceContainer = Color(0xFF202B24),
    surfaceContainerHigh = Color(0xFF27332B),
    surfaceContainerHighest = Color(0xFF303C34),
    outlineVariant = Color(0xFF3E5045),
    secondaryContainer = Color(0xFF273D31),
    onSecondaryContainer = Dawn,
    secondary = Mint,
    onSecondary = Forest,
    background = Color(0xFF101412),
    onBackground = Dawn,
    surface = Color(0xFF161A18),
    onSurface = Dawn,
    surfaceVariant = Color(0xFF243028),
    onSurfaceVariant = Color(0xFFBFC9BF),
)

@Composable
fun MorningGuardTheme(content: @Composable () -> Unit) {
    val dark = isSystemInDarkTheme()
    val view = LocalView.current
    val window = (view.context as? Activity)?.window
    if (!view.isInEditMode && window != null) {
        SideEffect {
            WindowCompat.getInsetsController(window, view).isAppearanceLightStatusBars = !dark
        }
    }
    MaterialTheme(
        colorScheme = if (dark) DarkColors else LightColors,
        typography = MorningGuardTypography,
        content = content,
    )
}
