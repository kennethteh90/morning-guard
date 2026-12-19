package com.morningguard.app.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.ui.graphics.Brush
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.unit.dp

@Composable
fun Sunrise() {
    val dark = isSystemInDarkTheme()
    Canvas(Modifier.fillMaxWidth().height(108.dp)) {
        val w = size.width
        val h = size.height
        val sun = Offset(w * .69f, h * .49f)
        val sky = if (dark) {
            listOf(Color(0xFF14293C), Color(0xFF785C64), Color(0xFFF5AD70))
        } else {
            listOf(Color(0xFFFFEBCB), Color(0xFFFFCC95), Color(0xFFFFB576))
        }
        drawRect(Brush.verticalGradient(sky))
        drawCircle(
            Brush.radialGradient(listOf(Color(0xC0FFF4B9), Color.Transparent), sun, h * .72f),
            radius = h * .72f,
            center = sun,
        )
        drawCircle(Color(0xFFFFF4C6), h * .23f, sun)
        fun ridge(start: Float, left: Float, right: Float, end: Float, color: Color) {
            val path = Path().apply {
                moveTo(0f, h * start)
                cubicTo(w * .36f, h * left, w * .62f, h * right, w, h * end)
                lineTo(w, h)
                lineTo(0f, h)
                close()
            }
            drawPath(path, color)
        }
        ridge(.63f, .16f, 1.06f, .44f, if (dark) Color(0xFF57525D) else Color(0xFFD99771))
        ridge(.82f, .96f, .34f, .64f, if (dark) Color(0xFF28454A) else Color(0xFF709887))
        ridge(.49f, .51f, 1.22f, .62f, if (dark) Color(0xFF102F30) else Color(0xFF275A4C))
        val wing = if (dark) Color(0xFFFFE4BA) else Color(0xFF714C37)
        fun bird(x: Float, y: Float, span: Float) {
            val wings = Path().apply {
                moveTo(x - span, y)
                quadraticTo(x - span * .35f, y, x, y + span * .45f)
                quadraticTo(x + span * .35f, y, x + span, y)
                quadraticTo(x + span * .4f, y + span * .22f, x, y + span * .74f)
                quadraticTo(x - span * .4f, y + span * .22f, x - span, y)
            }
            drawPath(wings, wing)
        }
        bird(w * .23f, h * .22f, 8.dp.toPx())
        bird(w * .30f, h * .31f, 6.dp.toPx())
    }
}
