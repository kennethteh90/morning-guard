package com.morningguard.app.ui.components

import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.pow
import kotlin.math.sin

enum class SunriseMood {
    DAWN_LOCKED,
    MORNING_UNLOCKED,
    TWILIGHT_INACTIVE,
    PEACE_MIST,
}

@Composable
fun Sunrise(
    modifier: Modifier = Modifier,
    height: Dp = 148.dp,
    mood: SunriseMood = SunriseMood.DAWN_LOCKED,
) {
    val dark = isSystemInDarkTheme()
    val transition = rememberInfiniteTransition(label = "sunrise_ambient")
    val phase by transition.animateFloat(
        initialValue = 0f,
        targetValue = (2.0 * PI).toFloat(),
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 12_000, easing = LinearEasing),
            repeatMode = RepeatMode.Restart,
        ),
        label = "sunrise_phase",
    )

    Canvas(modifier.fillMaxWidth().height(height)) {
        val w = size.width
        val h = size.height
        val waterY = h * 0.67f
        val sunX = w * if (mood == SunriseMood.TWILIGHT_INACTIVE) 0.66f else 0.56f
        val sunY = h * when (mood) {
            SunriseMood.DAWN_LOCKED -> 0.56f
            SunriseMood.MORNING_UNLOCKED -> 0.34f
            SunriseMood.TWILIGHT_INACTIVE -> 0.28f
            SunriseMood.PEACE_MIST -> 0.44f
        }

        val skyColors = when (mood) {
            SunriseMood.DAWN_LOCKED -> if (dark) {
                listOf(Color(0xFF1A1F33), Color(0xFF3D2E40), Color(0xFF8F4D3D), Color(0xFFD6804A))
            } else {
                listOf(Color(0xFF94B5D1), Color(0xFFE3C9BD), Color(0xFFFACC9E), Color(0xFFFFE3B3))
            }
            SunriseMood.MORNING_UNLOCKED -> if (dark) {
                listOf(Color(0xFF213D5C), Color(0xFF456175), Color(0xFFA68563), Color(0xFFE6B573))
            } else {
                listOf(Color(0xFF6BADD9), Color(0xFFABD4E6), Color(0xFFF2E3BD), Color(0xFFFFF0C7))
            }
            SunriseMood.TWILIGHT_INACTIVE ->
                listOf(Color(0xFF141C36), Color(0xFF242E4F), Color(0xFF3D4266), Color(0xFF61597A))
            SunriseMood.PEACE_MIST -> if (dark) {
                listOf(Color(0xFF1F2E2E), Color(0xFF2E4540), Color(0xFF4D6359), Color(0xFF7A8F7A))
            } else {
                listOf(Color(0xFFA3C4BF), Color(0xFFC7DED4), Color(0xFFE3EBD9), Color(0xFFF2F2E0))
            }
        }

        // 1. Sky
        drawRect(
            brush = Brush.verticalGradient(skyColors, startY = 0f, endY = waterY + 2f),
            size = Size(w, waterY + 2f),
        )

        // 2. Sun / Moon Glow & Disc
        val pulse = 1f + 0.03f * sin(phase)
        val sunCenter = Offset(sunX, sunY)
        val sunGlowColor = when (mood) {
            SunriseMood.TWILIGHT_INACTIVE -> Color(0xFFBDCBF2)
            SunriseMood.PEACE_MIST -> Color(0xFFE0EDD1)
            else -> Color(0xFFFFCA75)
        }
        drawCircle(
            brush = Brush.radialGradient(
                colors = listOf(sunGlowColor.copy(alpha = 0.55f), sunGlowColor.copy(alpha = 0.18f), Color.Transparent),
                center = sunCenter,
                radius = h * 0.72f * pulse,
            ),
            radius = h * 0.72f * pulse,
            center = sunCenter,
        )
        drawCircle(
            color = Color(0xFFFFFAE0),
            radius = h * 0.115f,
            center = sunCenter,
        )

        // 3. Far Alpine Mountain Ridge
        val farColor = when (mood) {
            SunriseMood.TWILIGHT_INACTIVE -> Color(0xFF29304D)
            SunriseMood.PEACE_MIST -> if (dark) Color(0xFF334D45) else Color(0xFF8AA89E)
            else -> if (dark) Color(0xFF473847) else Color(0xFF9994A6)
        }
        drawSmoothRidge(
            w = w,
            baseY = waterY + 4f,
            points = listOf(
                0.00f to waterY - h * 0.14f,
                0.14f to waterY - h * 0.25f,
                0.34f to waterY - h * 0.30f,
                0.55f to waterY - h * 0.20f,
                0.76f to waterY - h * 0.14f,
                0.88f to waterY - h * 0.24f,
                1.00f to waterY - h * 0.16f,
            ),
            color = farColor,
        )

        // 4. Valley Mist Band
        val mistColor = if (dark) Color(0xFFEBA87A) else Color(0xFFFFE6C7)
        drawRect(
            brush = Brush.verticalGradient(
                colors = listOf(Color.Transparent, mistColor.copy(alpha = 0.45f), Color.Transparent),
                startY = waterY - h * 0.17f,
                endY = waterY + h * 0.02f,
            ),
            topLeft = Offset(0f, waterY - h * 0.17f),
            size = Size(w, h * 0.19f),
        )

        // 5. Mid-Ground Pine Ridge
        val midColor = when (mood) {
            SunriseMood.TWILIGHT_INACTIVE -> Color(0xFF1C263B)
            else -> if (dark) Color(0xFF243838) else Color(0xFF4A7368)
        }
        drawSmoothRidge(
            w = w,
            baseY = waterY + 4f,
            points = listOf(
                0.00f to waterY - h * 0.11f,
                0.16f to waterY - h * 0.16f,
                0.35f to waterY - h * 0.10f,
                0.58f to waterY - h * 0.06f,
                0.82f to waterY - h * 0.12f,
                1.00f to waterY - h * 0.13f,
            ),
            color = midColor,
        )

        // 6. Near Forested Banks + Organic Conifer Silhouettes
        val nearColor = when (mood) {
            SunriseMood.TWILIGHT_INACTIVE -> Color(0xFF0D141F)
            else -> if (dark) Color(0xFF12211F) else Color(0xFF1B4332)
        }
        val leftBank = listOf(
            0.00f to waterY - h * 0.12f,
            0.14f to waterY - h * 0.08f,
            0.30f to waterY - h * 0.02f,
            0.44f to waterY + 1f,
        )
        val rightBank = listOf(
            0.66f to waterY + 1f,
            0.80f to waterY - h * 0.03f,
            0.92f to waterY - h * 0.09f,
            1.00f to waterY - h * 0.11f,
        )
        drawSmoothRidge(w = w, baseY = waterY + 2f, points = leftBank, color = nearColor)
        drawSmoothRidge(w = w, baseY = waterY + 2f, points = rightBank, color = nearColor)

        val pineSpecs = listOf(
            Triple(0.04f, 0.10f, 11),
            Triple(0.085f, 0.125f, 23),
            Triple(0.13f, 0.09f, 37),
            Triple(0.18f, 0.105f, 41),
            Triple(0.24f, 0.068f, 53),
            Triple(0.79f, 0.058f, 17),
            Triple(0.84f, 0.085f, 29),
            Triple(0.89f, 0.11f, 43),
            Triple(0.945f, 0.12f, 59),
            Triple(0.98f, 0.095f, 71),
        )
        for ((fx, relH, seed) in pineSpecs) {
            val groundY = if (fx < 0.5f) {
                interpolateY(fx, leftBank) + 2f
            } else {
                interpolateY(fx, rightBank) + 2f
            }
            drawConifer(x = w * fx, groundY = groundY, treeH = h * relH, seed = seed, color = nearColor)
        }

        // 7. Still Morning Lake Water + Rippling Sun Shimmer
        val waterColors = when (mood) {
            SunriseMood.TWILIGHT_INACTIVE -> listOf(Color(0xFF4A4D6E), Color(0xFF262E47), Color(0xFF141A2E))
            else -> if (dark) {
                listOf(Color(0xFF8A5747), Color(0xFF38333D), Color(0xFF1A1F29))
            } else {
                listOf(Color(0xFFF5CC9E), Color(0xFFA3ABB0), Color(0xFF4D6E6B))
            }
        }
        drawRect(
            brush = Brush.verticalGradient(waterColors, startY = waterY, endY = h),
            topLeft = Offset(0f, waterY),
            size = Size(w, h - waterY),
        )

        val lakeH = (h - waterY).coerceAtLeast(1f)
        val rippleCount = 16
        for (i in 0 until rippleCount) {
            val t = i.toFloat() / (rippleCount - 1)
            val y = waterY + 3f + t.pow(1.45f) * (lakeH - 6f)
            val baseW = w * 0.055f + t.pow(1.25f) * (w * 0.23f)
            val wave = sin(phase + i * 0.85f)
            val shiftX = wave * 4f * (0.35f + t * 0.65f)
            val ribbonW = baseW * (0.85f + 0.18f * cos(phase * 0.7f + i * 1.2f))
            val ribbonH = (1.2f + t * 2.0f).coerceAtLeast(1.1f)
            val alpha = (0.56f - t * 0.32f).coerceIn(0.08f, 0.7f)
            drawRoundRect(
                color = Color(0xFFFFF2C7).copy(alpha = alpha),
                topLeft = Offset(sunX + shiftX - ribbonW * 0.5f, y - ribbonH * 0.5f),
                size = Size(ribbonW, ribbonH),
                cornerRadius = CornerRadius(ribbonH * 0.5f, ribbonH * 0.5f),
            )
        }

        // 8. Gliding Birds
        if (mood != SunriseMood.TWILIGHT_INACTIVE) {
            val birdColor = if (dark) Color(0xFFF5D6B8).copy(alpha = 0.75f) else Color(0xFF2B3D38).copy(alpha = 0.65f)
            drawGlidingBird(w * 0.23f, h * 0.25f, 7.5.dp.toPx(), phase, birdColor)
            drawGlidingBird(w * 0.30f, h * 0.32f, 5.2.dp.toPx(), phase + 1.3f, birdColor)
        }
    }
}

private fun DrawScope.drawSmoothRidge(w: Float, baseY: Float, points: List<Pair<Float, Float>>, color: Color) {
    if (points.isEmpty()) return
    val path = Path().apply {
        moveTo(w * points.first().first, points.first().second)
        for (i in 1 until points.size) {
            val prev = points[i - 1]
            val curr = points[i]
            val midX = w * (prev.first + curr.first) * 0.5f
            val midY = (prev.second + curr.second) * 0.5f
            quadraticTo(w * prev.first, prev.second, midX, midY)
        }
        lineTo(w * points.last().first, points.last().second)
        lineTo(w * points.last().first, baseY)
        lineTo(w * points.first().first, baseY)
        close()
    }
    drawPath(path, color)
}

private fun interpolateY(fx: Float, points: List<Pair<Float, Float>>): Float {
    if (points.isEmpty()) return 0f
    if (fx <= points.first().first) return points.first().second
    if (fx >= points.last().first) return points.last().second
    for (i in 1 until points.size) {
        if (fx <= points[i].first) {
            val p0 = points[i - 1]
            val p1 = points[i]
            val t = ((fx - p0.first) / (p1.first - p0.first).coerceAtLeast(0.0001f))
            return p0.second + (p1.second - p0.second) * t
        }
    }
    return points.last().second
}

private fun DrawScope.drawConifer(x: Float, groundY: Float, treeH: Float, seed: Int, color: Color) {
    val baseHalfW = treeH * 0.25f
    val lean = ((seed % 5) - 2) * 0.45f
    val path = Path().apply {
        moveTo(x + lean, groundY - treeH)
        val tiers = 4
        for (tier in 1..tiers) {
            val p = tier.toFloat() / tiers
            val boughY = groundY - treeH * (1f - p * 0.88f)
            val boughW = baseHalfW * (0.35f + 0.7f * p)
            val tuckW = boughW * if (tier == tiers) 0.42f else 0.56f
            quadraticTo(x + boughW * 0.55f + lean * (1f - p), boughY - treeH * 0.04f, x + boughW + lean * (1f - p), boughY)
            lineTo(x + tuckW, boughY + treeH * 0.045f)
        }
        lineTo(x + baseHalfW * 0.16f, groundY)
        lineTo(x - baseHalfW * 0.16f, groundY)
        for (tier in tiers downTo 1) {
            val p = tier.toFloat() / tiers
            val boughY = groundY - treeH * (1f - p * 0.88f)
            val boughW = baseHalfW * (0.35f + 0.7f * p)
            val tuckW = boughW * if (tier == tiers) 0.42f else 0.56f
            lineTo(x - tuckW, boughY + treeH * 0.045f)
            quadraticTo(x - boughW * 0.75f + lean * (1f - p), boughY + treeH * 0.045f, x - boughW + lean * (1f - p), boughY)
        }
        close()
    }
    drawPath(path, color)
}

private fun DrawScope.drawGlidingBird(cx: Float, cy: Float, span: Float, phase: Float, color: Color) {
    val flap = sin(phase * 2f) * span * 0.14f
    val path = Path().apply {
        moveTo(cx - span, cy + flap)
        quadraticTo(cx - span * 0.42f, cy - span * 0.22f + flap * 0.4f, cx, cy + span * 0.28f)
        quadraticTo(cx + span * 0.42f, cy - span * 0.22f + flap * 0.4f, cx + span, cy + flap)
    }
    drawPath(
        path = path,
        color = color,
        style = Stroke(width = (span * 0.18f).coerceAtLeast(1.2f), cap = StrokeCap.Round, join = StrokeJoin.Round),
    )
}
