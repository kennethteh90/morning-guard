import SwiftUI

enum SunriseMood: Equatable {
    case dawnLocked
    case morningUnlocked
    case twilightInactive
    case peaceMist
}

/// Painterly, atmospheric dawn landscape with layered alpine ridges, feathered stratus clouds,
/// dense boreal conifer silhouettes, softened shoreline reflections, and perspective-correct
/// rippling water shimmer.
struct SunriseLandscape: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var mood: SunriseMood = .dawnLocked
    var animated: Bool = true

    var body: some View {
        if animated && !reduceMotion {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let elapsed = timeline.date.timeIntervalSinceReferenceDate
                landscapeCanvas(time: elapsed)
            }
        } else {
            landscapeCanvas(time: 4.2)
        }
    }

    private func landscapeCanvas(time: TimeInterval) -> some View {
        let palette = SunrisePalette.make(mood: mood, isDark: colorScheme == .dark)
        return Canvas { context, size in
            guard size.width > 1, size.height > 1 else { return }
            let w = size.width
            let h = size.height
            let waterY = h * 0.66
            let sunX = w * palette.sunXFraction
            let sunY = h * palette.sunYFraction

            // 1. Atmospheric Sky Gradient
            context.fill(
                Path(CGRect(origin: .zero, size: CGSize(width: w, height: waterY + 2))),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: palette.skyZenith, location: 0.0),
                        .init(color: palette.skyMid, location: 0.42),
                        .init(color: palette.skyWarm, location: 0.76),
                        .init(color: palette.skyHorizon, location: 1.0),
                    ]),
                    startPoint: CGPoint(x: w * 0.5, y: 0),
                    endPoint: CGPoint(x: w * 0.5, y: waterY)
                )
            )

            // 2. Stars & True Masked Crescent Moon (Twilight) or Sun & Atmospheric Scattering
            if mood == .twilightInactive {
                drawStars(in: &context, width: w, horizonY: waterY, time: time)
                drawCrescentMoon(in: &context, center: CGPoint(x: sunX, y: sunY), radius: h * 0.095, palette: palette)
            } else {
                drawSunAndAtmosphere(in: &context, center: CGPoint(x: sunX, y: sunY), width: w, height: h, time: time, palette: palette)
            }

            // 3. Soft Feathered Organic Cloud Wisps
            drawOrganicClouds(in: &context, width: w, height: h, time: time, palette: palette)

            // 4. Far Angular Alpine Ridge (with subtle atmospheric haze & sunlit face)
            let farPeaks: [(CGFloat, CGFloat)] = [
                (0.00, waterY - h * 0.15),
                (0.09, waterY - h * 0.23),
                (0.16, waterY - h * 0.20),
                (0.28, waterY - h * 0.31),
                (0.39, waterY - h * 0.21),
                (0.49, waterY - h * 0.24),
                (0.61, waterY - h * 0.14),
                (0.73, waterY - h * 0.19),
                (0.84, waterY - h * 0.28),
                (0.93, waterY - h * 0.21),
                (1.00, waterY - h * 0.17),
            ]
            let farRidge = buildAlpinePath(width: w, baseY: waterY + 4, peaks: farPeaks)
            context.fill(
                farRidge,
                with: .linearGradient(
                    Gradient(colors: [palette.farMountainTop, palette.farMountainBase]),
                    startPoint: CGPoint(x: sunX, y: waterY - h * 0.33),
                    endPoint: CGPoint(x: w * 0.5, y: waterY)
                )
            )

            // Subtle sunlit atmospheric ridge catch-light along far peaks
            var ridgeRim = Path()
            ridgeRim.move(to: CGPoint(x: w * farPeaks[0].0, y: farPeaks[0].1))
            for i in 1..<farPeaks.count {
                ridgeRim.addLine(to: CGPoint(x: w * farPeaks[i].0, y: farPeaks[i].1))
            }
            context.stroke(
                ridgeRim,
                with: .color(palette.sunGlow.opacity(mood == .twilightInactive ? 0.14 : 0.28)),
                style: StrokeStyle(lineWidth: 1.0, lineJoin: .round)
            )

            // 5. Soft Drifting Valley Mist Veil
            let mistDrift = CGFloat(sin(time * 0.25)) * 10.0
            let mistRect = CGRect(x: -24 + mistDrift, y: waterY - h * 0.19, width: w + 48, height: h * 0.22)
            context.fill(
                Path(mistRect),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: palette.mistColor.opacity(0.0), location: 0.0),
                        .init(color: palette.mistColor.opacity(0.52), location: 0.55),
                        .init(color: palette.mistColor.opacity(0.0), location: 1.0),
                    ]),
                    startPoint: CGPoint(x: 0, y: mistRect.minY),
                    endPoint: CGPoint(x: 0, y: mistRect.maxY)
                )
            )

            // 6. Mid-Ground Boreal Foothills with Distant Treeline Texture
            let midRidgePoints: [(CGFloat, CGFloat)] = [
                (0.00, waterY - h * 0.12),
                (0.14, waterY - h * 0.175),
                (0.29, waterY - h * 0.105),
                (0.45, waterY - h * 0.135),
                (0.60, waterY - h * 0.055),
                (0.75, waterY - h * 0.075),
                (0.89, waterY - h * 0.155),
                (1.00, waterY - h * 0.125),
            ]
            let midRidge = buildSmoothRidgePath(width: w, baseY: waterY + 4, points: midRidgePoints)
            context.fill(
                midRidge,
                with: .linearGradient(
                    Gradient(colors: [palette.midMountainTop, palette.midMountainBase]),
                    startPoint: CGPoint(x: sunX, y: waterY - h * 0.18),
                    endPoint: CGPoint(x: w * 0.5, y: waterY)
                )
            )
            // Soft distant treeline serrated micro-canopy along midground crest
            drawDistantTreeline(in: &context, width: w, height: h, ridgePoints: midRidgePoints, color: palette.midMountainTop)

            // 7. Foreground Forested Banks + Dense Clustered Boreal Conifers
            let leftShorePoints: [(CGFloat, CGFloat)] = [
                (0.00, waterY - h * 0.115),
                (0.09, waterY - h * 0.095),
                (0.19, waterY - h * 0.055),
                (0.31, waterY - h * 0.018),
                (0.42, waterY + 1),
            ]
            let rightShorePoints: [(CGFloat, CGFloat)] = [
                (0.67, waterY + 1),
                (0.77, waterY - h * 0.022),
                (0.86, waterY - h * 0.068),
                (0.94, waterY - h * 0.102),
                (1.00, waterY - h * 0.112),
            ]

            let leftTrees: [(CGFloat, CGFloat, CGFloat, Int)] = [
                (0.015, 0.115, 0.90, 7),
                (0.036, 0.085, 0.80, 13),
                (0.058, 0.135, 0.94, 23),
                (0.078, 0.096, 0.82, 31),
                (0.096, 0.072, 0.78, 37),
                (0.122, 0.118, 0.88, 41),
                (0.142, 0.084, 0.80, 47),
                (0.168, 0.098, 0.84, 53),
                (0.192, 0.068, 0.76, 61),
                (0.215, 0.082, 0.80, 67),
                (0.242, 0.058, 0.74, 73),
                (0.268, 0.044, 0.72, 79),
                (0.296, 0.036, 0.68, 83),
            ]
            let rightTrees: [(CGFloat, CGFloat, CGFloat, Int)] = [
                (0.752, 0.038, 0.70, 17),
                (0.778, 0.054, 0.76, 29),
                (0.806, 0.074, 0.82, 43),
                (0.832, 0.094, 0.88, 59),
                (0.854, 0.068, 0.78, 67),
                (0.878, 0.112, 0.92, 71),
                (0.902, 0.084, 0.82, 79),
                (0.926, 0.126, 0.94, 89),
                (0.952, 0.096, 0.86, 97),
                (0.976, 0.118, 0.90, 103),
                (0.994, 0.088, 0.84, 109),
            ]

            let nearForestPath = buildForestSilhouettePath(
                width: w,
                height: h,
                baseY: waterY + 2,
                leftShore: leftShorePoints,
                rightShore: rightShorePoints,
                leftTrees: leftTrees,
                rightTrees: rightTrees
            )
            context.fill(nearForestPath, with: .color(palette.nearShore))

            // 8. Still Morning Lake Water + Soft Blurred Treed Reflections + Perspective Shimmer
            drawLakeWater(
                in: &context,
                width: w,
                height: h,
                waterY: waterY,
                sunX: sunX,
                nearForestPath: nearForestPath,
                time: time,
                palette: palette
            )

            // 9. Graceful Gliding Birds (clear of top-left Active gate pill)
            if mood != .twilightInactive {
                drawGlidingBirds(in: &context, width: w, height: h, time: time, color: palette.birdColor)
            }
        }
    }

    // MARK: - Sky & Celestial Layers

    private func drawSunAndAtmosphere(
        in context: inout GraphicsContext,
        center: CGPoint,
        width: CGFloat,
        height: CGFloat,
        time: TimeInterval,
        palette: SunrisePalette
    ) {
        let pulse = 1.0 + 0.045 * sin(time * 0.9)
        let outerRadius = height * 0.82 * pulse
        let outerHalo = Path(ellipseIn: CGRect(x: center.x - outerRadius, y: center.y - outerRadius, width: outerRadius * 2, height: outerRadius * 2))
        context.fill(
            outerHalo,
            with: .radialGradient(
                Gradient(stops: [
                    .init(color: palette.sunGlow.opacity(0.58), location: 0.0),
                    .init(color: palette.sunGlow.opacity(0.24), location: 0.42),
                    .init(color: palette.sunGlow.opacity(0.0), location: 1.0),
                ]),
                center: center,
                startRadius: height * 0.06,
                endRadius: outerRadius
            )
        )

        let innerRadius = height * 0.25 * pulse
        let innerHalo = Path(ellipseIn: CGRect(x: center.x - innerRadius, y: center.y - innerRadius, width: innerRadius * 2, height: innerRadius * 2))
        context.fill(
            innerHalo,
            with: .radialGradient(
                Gradient(colors: [palette.sunCore.opacity(0.72), palette.sunGlow.opacity(0.0)]),
                center: center,
                startRadius: height * 0.04,
                endRadius: innerRadius
            )
        )

        let discRadius = height * palette.sunRadiusFraction
        let disc = Path(ellipseIn: CGRect(x: center.x - discRadius, y: center.y - discRadius, width: discRadius * 2, height: discRadius * 2))
        context.fill(
            disc,
            with: .linearGradient(
                Gradient(colors: [palette.sunCore, palette.sunRim]),
                startPoint: CGPoint(x: center.x, y: center.y - discRadius),
                endPoint: CGPoint(x: center.x, y: center.y + discRadius)
            )
        )
    }

    private func drawStars(in context: inout GraphicsContext, width: CGFloat, horizonY: CGFloat, time: TimeInterval) {
        // Carefully placed clear of top-left & top-right pill badges
        let starCoords: [(CGFloat, CGFloat, CGFloat, Double)] = [
            (0.08, 0.36, 1.1, 0.2), (0.18, 0.46, 0.9, 1.4), (0.29, 0.32, 1.3, 2.1),
            (0.39, 0.16, 1.2, 0.8), (0.48, 0.25, 1.0, 3.0), (0.54, 0.12, 1.4, 1.9),
            (0.44, 0.40, 0.85, 2.4), (0.76, 0.38, 1.2, 2.7), (0.86, 0.44, 1.0, 0.5),
            (0.92, 0.35, 1.1, 1.1), (0.60, 0.20, 0.95, 0.3),
        ]
        for (fx, fy, r, phase) in starCoords {
            let twinkle = 0.45 + 0.55 * (0.5 + 0.5 * sin(time * 1.3 + phase))
            let pt = CGPoint(x: width * fx, y: horizonY * fy)
            context.fill(
                Path(ellipseIn: CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2)),
                with: .color(Color.white.opacity(twinkle * 0.88))
            )
        }
    }

    /// Mathematically crisp crescent moon rendered via destinationOut circle subtraction in a transparency layer.
    private func drawCrescentMoon(
        in context: inout GraphicsContext,
        center: CGPoint,
        radius: CGFloat,
        palette: SunrisePalette
    ) {
        let glowRadius = radius * 3.4
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - glowRadius, y: center.y - glowRadius, width: glowRadius * 2, height: glowRadius * 2)),
            with: .radialGradient(
                Gradient(stops: [
                    .init(color: palette.sunGlow.opacity(0.38), location: 0.0),
                    .init(color: palette.sunGlow.opacity(0.12), location: 0.45),
                    .init(color: palette.sunGlow.opacity(0.0), location: 1.0),
                ]),
                center: center,
                startRadius: radius * 0.5,
                endRadius: glowRadius
            )
        )

        context.drawLayer { layer in
            let fullMoon = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            layer.fill(
                fullMoon,
                with: .linearGradient(
                    Gradient(colors: [palette.sunCore, palette.sunRim]),
                    startPoint: CGPoint(x: center.x - radius, y: center.y - radius),
                    endPoint: CGPoint(x: center.x + radius, y: center.y + radius)
                )
            )
            layer.blendMode = .destinationOut
            let cutCenter = CGPoint(x: center.x - radius * 0.42, y: center.y - radius * 0.24)
            let cutRadius = radius * 0.90
            let cutCircle = Path(ellipseIn: CGRect(x: cutCenter.x - cutRadius, y: cutCenter.y - cutRadius, width: cutRadius * 2, height: cutRadius * 2))
            layer.fill(cutCircle, with: .color(.black))
        }
    }

    /// Painterly, multi-lobe organic cloud wisps rendered with soft feather blur.
    private func drawOrganicClouds(
        in context: inout GraphicsContext,
        width: CGFloat,
        height: CGFloat,
        time: TimeInterval,
        palette: SunrisePalette
    ) {
        let cloudDefs: [(CGFloat, CGFloat, CGFloat, CGFloat, Double, Double)] = [
            (0.24, 0.22, 0.28, 13.0, 2.4, 0.34),
            (0.62, 0.16, 0.32, 11.0, 1.8, 0.30),
            (0.84, 0.29, 0.24, 9.5, 2.9, 0.26),
        ]

        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 3.2))
            for (baseX, baseY, relW, cloudH, speed, opacity) in cloudDefs {
                let rawDrift = (time * speed).truncatingRemainder(dividingBy: Double(width * 0.24))
                let drift = CGFloat(rawDrift) - width * 0.12
                let cx = width * baseX + drift
                let cy = height * baseY
                let cw = width * relW

                var cloud = Path()
                // Tapered organic stratus base + gentle billowing upper lobes
                cloud.move(to: CGPoint(x: cx - cw * 0.5, y: cy + cloudH * 0.22))
                cloud.addCurve(
                    to: CGPoint(x: cx - cw * 0.16, y: cy - cloudH * 0.42),
                    control1: CGPoint(x: cx - cw * 0.38, y: cy - cloudH * 0.18),
                    control2: CGPoint(x: cx - cw * 0.26, y: cy - cloudH * 0.44)
                )
                cloud.addCurve(
                    to: CGPoint(x: cx + cw * 0.18, y: cy - cloudH * 0.30),
                    control1: CGPoint(x: cx - cw * 0.02, y: cy - cloudH * 0.56),
                    control2: CGPoint(x: cx + cw * 0.09, y: cy - cloudH * 0.45)
                )
                cloud.addCurve(
                    to: CGPoint(x: cx + cw * 0.5, y: cy + cloudH * 0.20),
                    control1: CGPoint(x: cx + cw * 0.32, y: cy - cloudH * 0.22),
                    control2: CGPoint(x: cx + cw * 0.42, y: cy + cloudH * 0.06)
                )
                cloud.addQuadCurve(
                    to: CGPoint(x: cx - cw * 0.5, y: cy + cloudH * 0.22),
                    control: CGPoint(x: cx, y: cy + cloudH * 0.36)
                )
                cloud.closeSubpath()

                layer.fill(
                    cloud,
                    with: .linearGradient(
                        Gradient(colors: [
                            palette.cloudColor.opacity(opacity),
                            palette.sunGlow.opacity(opacity * 0.55),
                        ]),
                        startPoint: CGPoint(x: cx, y: cy - cloudH * 0.5),
                        endPoint: CGPoint(x: cx, y: cy + cloudH * 0.35)
                    )
                )
            }
        }
    }

    // MARK: - Alpine Ridges & Boreal Forest

    private func buildAlpinePath(width: CGFloat, baseY: CGFloat, peaks: [(CGFloat, CGFloat)]) -> Path {
        var path = Path()
        guard let first = peaks.first else { return path }
        path.move(to: CGPoint(x: width * first.0, y: first.1))
        for i in 1..<peaks.count {
            path.addLine(to: CGPoint(x: width * peaks[i].0, y: peaks[i].1))
        }
        path.addLine(to: CGPoint(x: width, y: baseY))
        path.addLine(to: CGPoint(x: 0, y: baseY))
        path.closeSubpath()
        return path
    }

    private func buildSmoothRidgePath(width: CGFloat, baseY: CGFloat, points: [(CGFloat, CGFloat)]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: CGPoint(x: width * first.0, y: first.1))
        for i in 1..<points.count {
            let p0 = CGPoint(x: width * points[i - 1].0, y: points[i - 1].1)
            let p1 = CGPoint(x: width * points[i].0, y: points[i].1)
            let mid = CGPoint(x: (p0.x + p1.x) * 0.5, y: (p0.y + p1.y) * 0.5)
            path.addQuadCurve(to: mid, control: p0)
        }
        if let last = points.last {
            path.addLine(to: CGPoint(x: width * last.0, y: last.1))
        }
        path.addLine(to: CGPoint(x: width, y: baseY))
        path.addLine(to: CGPoint(x: 0, y: baseY))
        path.closeSubpath()
        return path
    }

    /// Adds a subtle serrated distant pine canopy along the midground hill so it doesn't look bald.
    private func drawDistantTreeline(
        in context: inout GraphicsContext,
        width: CGFloat,
        height: CGFloat,
        ridgePoints: [(CGFloat, CGFloat)],
        color: Color
    ) {
        let count = 44
        var path = Path()
        for i in 0..<count {
            let fx = (CGFloat(i) + 0.5) / CGFloat(count)
            let baseY = interpolateShoreY(at: fx, points: ridgePoints) + 1.5
            let seed = (i * 37 + 13) % 19
            let treeH = height * (0.014 + CGFloat(seed) * 0.0012)
            let halfW = treeH * 0.38
            let x = width * fx
            path.move(to: CGPoint(x: x, y: baseY - treeH))
            path.addLine(to: CGPoint(x: x + halfW, y: baseY + 1))
            path.addLine(to: CGPoint(x: x - halfW, y: baseY + 1))
            path.closeSubpath()
        }
        context.fill(path, with: .color(color.opacity(0.82)))
    }

    private func buildForestSilhouettePath(
        width: CGFloat,
        height: CGFloat,
        baseY: CGFloat,
        leftShore: [(CGFloat, CGFloat)],
        rightShore: [(CGFloat, CGFloat)],
        leftTrees: [(CGFloat, CGFloat, CGFloat, Int)],
        rightTrees: [(CGFloat, CGFloat, CGFloat, Int)]
    ) -> Path {
        var combined = Path()

        func appendBank(_ points: [(CGFloat, CGFloat)]) {
            guard let first = points.first, let last = points.last else { return }
            combined.move(to: CGPoint(x: width * first.0, y: first.1))
            for i in 1..<points.count {
                let prev = CGPoint(x: width * points[i - 1].0, y: points[i - 1].1)
                let curr = CGPoint(x: width * points[i].0, y: points[i].1)
                let ctrl = CGPoint(x: (prev.x + curr.x) * 0.5, y: prev.y)
                combined.addQuadCurve(to: curr, control: ctrl)
            }
            combined.addLine(to: CGPoint(x: width * last.0, y: baseY))
            combined.addLine(to: CGPoint(x: width * first.0, y: baseY))
            combined.closeSubpath()
        }

        appendBank(leftShore)
        appendBank(rightShore)

        func appendTrees(_ specs: [(CGFloat, CGFloat, CGFloat, Int)], shore: [(CGFloat, CGFloat)]) {
            for (fx, relHeight, widthFactor, seed) in specs {
                let x = width * fx
                let groundY = interpolateShoreY(at: fx, points: shore) + 3.0
                let treeH = height * relHeight
                let baseHalfW = treeH * 0.25 * widthFactor
                let lean = CGFloat((seed % 5) - 2) * 0.5
                let tiers = 4 + (seed % 2)

                combined.move(to: CGPoint(x: x + lean, y: groundY - treeH))
                for tier in 1...tiers {
                    let p = CGFloat(tier) / CGFloat(tiers)
                    let jitter = CGFloat(((seed * 17 + tier * 31) % 13) - 6) * 0.03
                    let boughY = groundY - treeH * (1.0 - p * 0.90)
                    let boughW = baseHalfW * (0.28 + 0.78 * p + jitter)
                    let tuckW = boughW * (tier == tiers ? 0.44 : 0.54)
                    let tuckY = boughY + treeH * 0.042
                    combined.addQuadCurve(
                        to: CGPoint(x: x + boughW + lean * (1 - p), y: boughY),
                        control: CGPoint(x: x + boughW * 0.58 + lean * (1 - p), y: boughY - treeH * 0.035)
                    )
                    combined.addLine(to: CGPoint(x: x + tuckW, y: tuckY))
                }
                combined.addLine(to: CGPoint(x: x + baseHalfW * 0.16, y: groundY))
                combined.addLine(to: CGPoint(x: x - baseHalfW * 0.16, y: groundY))
                for tier in stride(from: tiers, through: 1, by: -1) {
                    let p = CGFloat(tier) / CGFloat(tiers)
                    let jitter = CGFloat(((seed * 23 + tier * 19) % 13) - 6) * 0.03
                    let boughY = groundY - treeH * (1.0 - p * 0.90)
                    let boughW = baseHalfW * (0.28 + 0.78 * p - jitter)
                    let tuckW = boughW * (tier == tiers ? 0.44 : 0.54)
                    let tuckY = boughY + treeH * 0.042
                    combined.addLine(to: CGPoint(x: x - tuckW, y: tuckY))
                    combined.addQuadCurve(
                        to: CGPoint(x: x - boughW + lean * (1 - p), y: boughY),
                        control: CGPoint(x: x - boughW * 0.74 + lean * (1 - p), y: tuckY)
                    )
                }
                combined.closeSubpath()
            }
        }

        appendTrees(leftTrees, shore: leftShore)
        appendTrees(rightTrees, shore: rightShore)
        return combined
    }

    private func interpolateShoreY(at fx: CGFloat, points: [(CGFloat, CGFloat)]) -> CGFloat {
        guard let first = points.first, let last = points.last else { return 0 }
        if fx <= first.0 { return first.1 }
        if fx >= last.0 { return last.1 }
        for i in 1..<points.count {
            if fx <= points[i].0 {
                let p0 = points[i - 1]
                let p1 = points[i]
                let t = (fx - p0.0) / max(0.0001, p1.0 - p0.0)
                return p0.1 + (p1.1 - p0.1) * t
            }
        }
        return last.1
    }

    // MARK: - Lake Water, Blurred Treed Reflections & Perspective Shimmer

    private func drawLakeWater(
        in context: inout GraphicsContext,
        width: CGFloat,
        height: CGFloat,
        waterY: CGFloat,
        sunX: CGFloat,
        nearForestPath: Path,
        time: TimeInterval,
        palette: SunrisePalette
    ) {
        let lakeH = max(1, height - waterY)
        let waterRect = CGRect(x: 0, y: waterY, width: width, height: lakeH)

        // Base water gradient
        context.fill(
            Path(waterRect),
            with: .linearGradient(
                Gradient(stops: [
                    .init(color: palette.waterHorizon, location: 0.0),
                    .init(color: palette.waterMid, location: 0.44),
                    .init(color: palette.waterDeep, location: 1.0),
                ]),
                startPoint: CGPoint(x: width * 0.5, y: waterY),
                endPoint: CGPoint(x: width * 0.5, y: height)
            )
        )

        // Soft vertically-compressed & blurred reflection of the actual treed shoreline
        context.drawLayer { layer in
            layer.clip(to: Path(waterRect))
            layer.addFilter(.blur(radius: 2.2))
            layer.opacity = 0.34
            var reflected = nearForestPath
            let transform = CGAffineTransform(translationX: 0, y: waterY)
                .scaledBy(x: 1.0, y: -0.62)
                .translatedBy(x: 0, y: -waterY)
            reflected = reflected.applying(transform)
            layer.fill(reflected, with: .color(palette.nearShore))
        }

        // Subtle mist/contact softening at the shoreline (no harsh ruler line)
        let contactRect = CGRect(x: 0, y: waterY - 2.5, width: width, height: 6.0)
        context.fill(
            Path(contactRect),
            with: .linearGradient(
                Gradient(stops: [
                    .init(color: palette.mistColor.opacity(0.0), location: 0.0),
                    .init(color: palette.mistColor.opacity(0.32), location: 0.5),
                    .init(color: palette.mistColor.opacity(0.0), location: 1.0),
                ]),
                startPoint: CGPoint(x: 0, y: contactRect.minY),
                endPoint: CGPoint(x: 0, y: contactRect.maxY)
            )
        )

        // Soft radial light bloom on the water (clipped to full waterRect so there are zero vertical box edges)
        context.fill(
            Path(waterRect),
            with: .radialGradient(
                Gradient(stops: [
                    .init(color: palette.shimmerColor.opacity(0.36), location: 0.0),
                    .init(color: palette.shimmerColor.opacity(0.14), location: 0.45),
                    .init(color: palette.shimmerColor.opacity(0.0), location: 1.0),
                ]),
                center: CGPoint(x: sunX, y: waterY + lakeH * 0.08),
                startRadius: 2,
                endRadius: lakeH * 1.35
            )
        )

        // Organic, perspective-foreshortened broken specular glints (not evenly-spaced Venetian blinds)
        let bands = 14
        for i in 0..<bands {
            let t = CGFloat(i) / CGFloat(bands - 1)
            let y = waterY + 2.5 + pow(t, 1.65) * (lakeH - 5.5)
            let maxSpan = width * (0.045 + pow(t, 1.35) * 0.21)
            let subGlints = (i < 4) ? 2 : 3
            for g in 0..<subGlints {
                let seed = Double(i * 17 + g * 29)
                let wave = sin(time * 1.85 + seed * 0.43)
                let wave2 = cos(time * 1.15 + seed * 0.71)
                let spread = CGFloat(g - (subGlints - 1) / 2) * maxSpan * 0.32
                let jitterX = CGFloat(wave * 5.2 + wave2 * 2.4) * (0.35 + t * 0.75)
                let glintW = maxSpan * CGFloat(0.28 + 0.26 * (0.5 + 0.5 * wave2)) * (g == 1 ? 1.18 : 0.78)
                let glintH = max(0.9, 0.95 + t * 1.65)
                let alpha = (0.62 - Double(t) * 0.36) * (0.62 + 0.38 * (0.5 + 0.5 * wave))

                let rect = CGRect(
                    x: sunX + spread + jitterX - glintW * 0.5,
                    y: y + CGFloat(g % 2) * (0.8 + t * 1.4) - glintH * 0.5,
                    width: glintW,
                    height: glintH
                )
                context.fill(
                    Path(roundedRect: rect, cornerRadius: glintH * 0.5),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: palette.shimmerColor.opacity(0.0), location: 0.0),
                            .init(color: palette.shimmerColor.opacity(alpha), location: 0.35),
                            .init(color: palette.shimmerColor.opacity(alpha), location: 0.65),
                            .init(color: palette.shimmerColor.opacity(0.0), location: 1.0),
                        ]),
                        startPoint: CGPoint(x: rect.minX, y: rect.midY),
                        endPoint: CGPoint(x: rect.maxX, y: rect.midY)
                    )
                )
            }
        }
    }

    // MARK: - Gliding Birds (clear of top-left pill)

    private func drawGlidingBirds(
        in context: inout GraphicsContext,
        width: CGFloat,
        height: CGFloat,
        time: TimeInterval,
        color: Color
    ) {
        let birds: [(CGFloat, CGFloat, CGFloat, Double)] = [
            (0.29, 0.34, 7.2, 0.0),
            (0.36, 0.39, 5.0, 1.3),
            (0.23, 0.39, 4.3, 2.5),
        ]
        for (fx, fy, span, phase) in birds {
            let driftX = CGFloat(sin(time * 0.42 + phase)) * 7.5
            let driftY = CGFloat(cos(time * 0.58 + phase)) * 2.4
            let flap = CGFloat(sin(time * 2.8 + phase)) * span * 0.16
            let cx = width * fx + driftX
            let cy = height * fy + driftY

            var wings = Path()
            wings.move(to: CGPoint(x: cx - span, y: cy + flap))
            wings.addQuadCurve(
                to: CGPoint(x: cx, y: cy + span * 0.26),
                control: CGPoint(x: cx - span * 0.42, y: cy - span * 0.24 + flap * 0.4)
            )
            wings.addQuadCurve(
                to: CGPoint(x: cx + span, y: cy + flap),
                control: CGPoint(x: cx + span * 0.42, y: cy - span * 0.24 + flap * 0.4)
            )
            context.stroke(
                wings,
                with: .color(color),
                style: StrokeStyle(lineWidth: max(1.1, span * 0.18), lineCap: .round, lineJoin: .round)
            )
        }
    }
}

// MARK: - State-Aware Atmospheric Palettes

private struct SunrisePalette {
    let skyZenith: Color
    let skyMid: Color
    let skyWarm: Color
    let skyHorizon: Color
    let sunCore: Color
    let sunRim: Color
    let sunGlow: Color
    let sunXFraction: CGFloat
    let sunYFraction: CGFloat
    let sunRadiusFraction: CGFloat
    let cloudColor: Color
    let farMountainTop: Color
    let farMountainBase: Color
    let mistColor: Color
    let midMountainTop: Color
    let midMountainBase: Color
    let nearShore: Color
    let waterHorizon: Color
    let waterMid: Color
    let waterDeep: Color
    let shimmerColor: Color
    let birdColor: Color

    static func make(mood: SunriseMood, isDark: Bool) -> SunrisePalette {
        switch mood {
        case .dawnLocked:
            if isDark {
                return SunrisePalette(
                    skyZenith: Color(red: 0.10, green: 0.12, blue: 0.20),
                    skyMid: Color(red: 0.24, green: 0.18, blue: 0.25),
                    skyWarm: Color(red: 0.56, green: 0.30, blue: 0.24),
                    skyHorizon: Color(red: 0.84, green: 0.50, blue: 0.29),
                    sunCore: Color(red: 1.00, green: 0.94, blue: 0.78),
                    sunRim: Color(red: 0.95, green: 0.62, blue: 0.30),
                    sunGlow: Color(red: 0.96, green: 0.60, blue: 0.28),
                    sunXFraction: 0.56,
                    sunYFraction: 0.55,
                    sunRadiusFraction: 0.12,
                    cloudColor: Color(red: 0.98, green: 0.78, blue: 0.62),
                    farMountainTop: Color(red: 0.28, green: 0.22, blue: 0.28),
                    farMountainBase: Color(red: 0.44, green: 0.28, blue: 0.27),
                    mistColor: Color(red: 0.92, green: 0.66, blue: 0.48),
                    midMountainTop: Color(red: 0.20, green: 0.22, blue: 0.24),
                    midMountainBase: Color(red: 0.14, green: 0.18, blue: 0.19),
                    nearShore: Color(red: 0.08, green: 0.13, blue: 0.12),
                    waterHorizon: Color(red: 0.54, green: 0.34, blue: 0.28),
                    waterMid: Color(red: 0.22, green: 0.20, blue: 0.24),
                    waterDeep: Color(red: 0.10, green: 0.12, blue: 0.16),
                    shimmerColor: Color(red: 1.00, green: 0.82, blue: 0.52),
                    birdColor: Color(red: 0.96, green: 0.84, blue: 0.72).opacity(0.75)
                )
            } else {
                return SunrisePalette(
                    skyZenith: Color(red: 0.58, green: 0.71, blue: 0.82),
                    skyMid: Color(red: 0.89, green: 0.79, blue: 0.74),
                    skyWarm: Color(red: 0.98, green: 0.80, blue: 0.62),
                    skyHorizon: Color(red: 1.00, green: 0.89, blue: 0.70),
                    sunCore: Color(red: 1.00, green: 0.98, blue: 0.88),
                    sunRim: Color(red: 0.98, green: 0.74, blue: 0.42),
                    sunGlow: Color(red: 1.00, green: 0.79, blue: 0.46),
                    sunXFraction: 0.56,
                    sunYFraction: 0.55,
                    sunRadiusFraction: 0.12,
                    cloudColor: Color(red: 1.00, green: 0.95, blue: 0.88),
                    farMountainTop: Color(red: 0.60, green: 0.58, blue: 0.65),
                    farMountainBase: Color(red: 0.78, green: 0.65, blue: 0.60),
                    mistColor: Color(red: 1.00, green: 0.90, blue: 0.78),
                    midMountainTop: Color(red: 0.34, green: 0.46, blue: 0.43),
                    midMountainBase: Color(red: 0.25, green: 0.38, blue: 0.35),
                    nearShore: Color(red: 0.12, green: 0.26, blue: 0.21),
                    waterHorizon: Color(red: 0.96, green: 0.80, blue: 0.62),
                    waterMid: Color(red: 0.64, green: 0.67, blue: 0.69),
                    waterDeep: Color(red: 0.30, green: 0.43, blue: 0.42),
                    shimmerColor: Color(red: 1.00, green: 0.95, blue: 0.78),
                    birdColor: Color(red: 0.22, green: 0.24, blue: 0.24).opacity(0.68)
                )
            }

        case .morningUnlocked:
            if isDark {
                return SunrisePalette(
                    skyZenith: Color(red: 0.13, green: 0.24, blue: 0.36),
                    skyMid: Color(red: 0.27, green: 0.38, blue: 0.46),
                    skyWarm: Color(red: 0.65, green: 0.52, blue: 0.39),
                    skyHorizon: Color(red: 0.90, green: 0.71, blue: 0.45),
                    sunCore: Color(red: 1.00, green: 0.97, blue: 0.86),
                    sunRim: Color(red: 0.98, green: 0.76, blue: 0.40),
                    sunGlow: Color(red: 1.00, green: 0.78, blue: 0.42),
                    sunXFraction: 0.56,
                    sunYFraction: 0.33,
                    sunRadiusFraction: 0.115,
                    cloudColor: Color(red: 1.00, green: 0.94, blue: 0.84),
                    farMountainTop: Color(red: 0.26, green: 0.35, blue: 0.39),
                    farMountainBase: Color(red: 0.38, green: 0.42, blue: 0.40),
                    mistColor: Color(red: 0.96, green: 0.84, blue: 0.64),
                    midMountainTop: Color(red: 0.18, green: 0.32, blue: 0.28),
                    midMountainBase: Color(red: 0.13, green: 0.25, blue: 0.22),
                    nearShore: Color(red: 0.08, green: 0.18, blue: 0.15),
                    waterHorizon: Color(red: 0.66, green: 0.56, blue: 0.42),
                    waterMid: Color(red: 0.22, green: 0.33, blue: 0.36),
                    waterDeep: Color(red: 0.11, green: 0.19, blue: 0.22),
                    shimmerColor: Color(red: 1.00, green: 0.91, blue: 0.66),
                    birdColor: Color(red: 0.98, green: 0.93, blue: 0.82).opacity(0.78)
                )
            } else {
                return SunrisePalette(
                    skyZenith: Color(red: 0.42, green: 0.68, blue: 0.85),
                    skyMid: Color(red: 0.67, green: 0.83, blue: 0.90),
                    skyWarm: Color(red: 0.95, green: 0.89, blue: 0.74),
                    skyHorizon: Color(red: 1.00, green: 0.94, blue: 0.78),
                    sunCore: Color(red: 1.00, green: 0.99, blue: 0.92),
                    sunRim: Color(red: 1.00, green: 0.83, blue: 0.46),
                    sunGlow: Color(red: 1.00, green: 0.88, blue: 0.55),
                    sunXFraction: 0.56,
                    sunYFraction: 0.33,
                    sunRadiusFraction: 0.115,
                    cloudColor: Color.white,
                    farMountainTop: Color(red: 0.49, green: 0.63, blue: 0.68),
                    farMountainBase: Color(red: 0.66, green: 0.75, blue: 0.72),
                    mistColor: Color(red: 0.98, green: 0.95, blue: 0.86),
                    midMountainTop: Color(red: 0.26, green: 0.47, blue: 0.41),
                    midMountainBase: Color(red: 0.19, green: 0.38, blue: 0.32),
                    nearShore: Color(red: 0.10, green: 0.27, blue: 0.21),
                    waterHorizon: Color(red: 0.92, green: 0.88, blue: 0.76),
                    waterMid: Color(red: 0.47, green: 0.68, blue: 0.74),
                    waterDeep: Color(red: 0.22, green: 0.44, blue: 0.47),
                    shimmerColor: Color(red: 1.00, green: 0.97, blue: 0.84),
                    birdColor: Color(red: 0.14, green: 0.26, blue: 0.24).opacity(0.65)
                )
            }

        case .twilightInactive:
            return SunrisePalette(
                skyZenith: Color(red: 0.08, green: 0.11, blue: 0.21),
                skyMid: Color(red: 0.14, green: 0.18, blue: 0.31),
                skyWarm: Color(red: 0.24, green: 0.26, blue: 0.40),
                skyHorizon: Color(red: 0.38, green: 0.35, blue: 0.48),
                sunCore: Color(red: 0.98, green: 0.96, blue: 0.86),
                sunRim: Color(red: 0.84, green: 0.87, blue: 0.95),
                sunGlow: Color(red: 0.74, green: 0.80, blue: 0.95),
                sunXFraction: 0.64,
                sunYFraction: 0.27,
                sunRadiusFraction: 0.095,
                cloudColor: Color(red: 0.68, green: 0.72, blue: 0.86),
                farMountainTop: Color(red: 0.16, green: 0.19, blue: 0.30),
                farMountainBase: Color(red: 0.22, green: 0.23, blue: 0.34),
                mistColor: Color(red: 0.56, green: 0.58, blue: 0.74),
                midMountainTop: Color(red: 0.11, green: 0.15, blue: 0.23),
                midMountainBase: Color(red: 0.08, green: 0.11, blue: 0.18),
                nearShore: Color(red: 0.05, green: 0.08, blue: 0.12),
                waterHorizon: Color(red: 0.29, green: 0.30, blue: 0.43),
                waterMid: Color(red: 0.15, green: 0.18, blue: 0.28),
                waterDeep: Color(red: 0.08, green: 0.10, blue: 0.18),
                shimmerColor: Color(red: 0.90, green: 0.92, blue: 1.00),
                birdColor: Color.white.opacity(0.4)
            )

        case .peaceMist:
            if isDark {
                return SunrisePalette(
                    skyZenith: Color(red: 0.12, green: 0.18, blue: 0.18),
                    skyMid: Color(red: 0.18, green: 0.27, blue: 0.25),
                    skyWarm: Color(red: 0.30, green: 0.39, blue: 0.35),
                    skyHorizon: Color(red: 0.48, green: 0.56, blue: 0.48),
                    sunCore: Color(red: 0.95, green: 0.98, blue: 0.91),
                    sunRim: Color(red: 0.72, green: 0.84, blue: 0.74),
                    sunGlow: Color(red: 0.68, green: 0.82, blue: 0.72),
                    sunXFraction: 0.56,
                    sunYFraction: 0.44,
                    sunRadiusFraction: 0.11,
                    cloudColor: Color(red: 0.84, green: 0.92, blue: 0.86),
                    farMountainTop: Color(red: 0.20, green: 0.30, blue: 0.27),
                    farMountainBase: Color(red: 0.28, green: 0.38, blue: 0.34),
                    mistColor: Color(red: 0.74, green: 0.84, blue: 0.76),
                    midMountainTop: Color(red: 0.14, green: 0.24, blue: 0.21),
                    midMountainBase: Color(red: 0.10, green: 0.19, blue: 0.17),
                    nearShore: Color(red: 0.07, green: 0.14, blue: 0.12),
                    waterHorizon: Color(red: 0.36, green: 0.46, blue: 0.41),
                    waterMid: Color(red: 0.18, green: 0.27, blue: 0.25),
                    waterDeep: Color(red: 0.09, green: 0.15, blue: 0.14),
                    shimmerColor: Color(red: 0.88, green: 0.95, blue: 0.88),
                    birdColor: Color(red: 0.85, green: 0.93, blue: 0.87).opacity(0.7)
                )
            } else {
                return SunrisePalette(
                    skyZenith: Color(red: 0.64, green: 0.77, blue: 0.75),
                    skyMid: Color(red: 0.78, green: 0.87, blue: 0.83),
                    skyWarm: Color(red: 0.89, green: 0.92, blue: 0.85),
                    skyHorizon: Color(red: 0.95, green: 0.95, blue: 0.88),
                    sunCore: Color(red: 1.00, green: 0.99, blue: 0.94),
                    sunRim: Color(red: 0.88, green: 0.92, blue: 0.78),
                    sunGlow: Color(red: 0.88, green: 0.93, blue: 0.82),
                    sunXFraction: 0.56,
                    sunYFraction: 0.44,
                    sunRadiusFraction: 0.11,
                    cloudColor: Color.white,
                    farMountainTop: Color(red: 0.54, green: 0.66, blue: 0.62),
                    farMountainBase: Color(red: 0.70, green: 0.78, blue: 0.74),
                    mistColor: Color(red: 0.95, green: 0.97, blue: 0.93),
                    midMountainTop: Color(red: 0.30, green: 0.47, blue: 0.41),
                    midMountainBase: Color(red: 0.22, green: 0.39, blue: 0.34),
                    nearShore: Color(red: 0.12, green: 0.27, blue: 0.22),
                    waterHorizon: Color(red: 0.85, green: 0.90, blue: 0.85),
                    waterMid: Color(red: 0.56, green: 0.70, blue: 0.67),
                    waterDeep: Color(red: 0.28, green: 0.45, blue: 0.42),
                    shimmerColor: Color(red: 0.98, green: 0.99, blue: 0.94),
                    birdColor: Color(red: 0.16, green: 0.29, blue: 0.25).opacity(0.62)
                )
            }
        }
    }
}
