import SwiftUI

struct PomodoroGraphicCanvas: View {
    let style: PomodoroGraphicStyle
    let progress: Double
    let accentColor: Color
    let isRunning: Bool
    let timeText: String
    let subtitleText: String

    var body: some View {
        ZStack {
            switch style {
            case .tomato:
                ClassicTomatoGraphic(progress: progress, accentColor: accentColor, isRunning: isRunning)
            case .sprout:
                GrowingSproutGraphic(progress: progress, accentColor: accentColor, isRunning: isRunning)
            case .hourglass:
                SandHourglassGraphic(progress: progress, accentColor: accentColor, isRunning: isRunning)
            case .candle:
                StudyCandleGraphic(progress: progress, accentColor: accentColor, isRunning: isRunning)
            case .orbit:
                StudyOrbitRingGraphic(progress: progress, accentColor: accentColor, isRunning: isRunning)
            }

            VStack(spacing: 4) {
                Text(timeText)
                    .font(.system(size: (style == .hourglass || style == .candle) ? 40 : 48, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(style == .tomato ? Color.white : Color.primary)
                    .shadow(color: style == .tomato ? .black.opacity(0.25) : .clear, radius: 4, y: 2)
                    .offset(y: textOffsetY)

                Text(subtitleText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(style == .tomato ? Color.white.opacity(0.9) : Color.secondary)
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .offset(y: textOffsetY - 2)
            }
        }
        .frame(width: 260, height: 260)
        .animation(.easeInOut(duration: 0.45), value: progress)
    }

    private var textOffsetY: CGFloat {
        switch style {
        case .sprout: return 56
        case .hourglass, .candle: return 82
        case .tomato: return 14
        case .orbit: return 0
        }
    }
}

// MARK: - 1. Classic Tomato Graphic

struct ClassicTomatoGraphic: View {
    let progress: Double
    let accentColor: Color
    let isRunning: Bool

    @State private var breathe = false

    var body: some View {
        ZStack {
            // Outer radial progress halo
            Circle()
                .stroke(accentColor.opacity(0.16), lineWidth: 10)
                .frame(width: 252, height: 252)

            Circle()
                .trim(from: 0, to: max(0.01, progress))
                .stroke(
                    AngularGradient(
                        colors: [accentColor.opacity(0.7), accentColor],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 252, height: 252)

            // Tomato body
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [accentColor.opacity(0.92), accentColor, accentColor.opacity(0.78)],
                        center: UnitPoint(x: 0.35, y: 0.30),
                        startRadius: 10,
                        endRadius: 120
                    )
                )
                .frame(width: 214, height: 190)
                .offset(y: 12)
                .shadow(color: accentColor.opacity(0.32), radius: 18, y: 12)
                .scaleEffect(isRunning && breathe ? 1.02 : 1.0)

            // Gloss highlight
            Ellipse()
                .fill(Color.white.opacity(0.22))
                .frame(width: 68, height: 28)
                .rotationEffect(.degrees(-24))
                .offset(x: -50, y: -38)

            // Green stem & calyx leaves
            Group {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(red: 0.16, green: 0.55, blue: 0.25))
                    .frame(width: 10, height: 28)
                    .offset(y: -88)
                    .rotationEffect(.degrees(8), anchor: .bottom)

                LeafShape()
                    .fill(Color(red: 0.22, green: 0.68, blue: 0.32))
                    .frame(width: 56, height: 24)
                    .rotationEffect(.degrees(-18))
                    .offset(x: -26, y: -74)

                LeafShape()
                    .fill(Color(red: 0.19, green: 0.62, blue: 0.28))
                    .frame(width: 56, height: 24)
                    .scaleEffect(x: -1, y: 1)
                    .rotationEffect(.degrees(18))
                    .offset(x: 26, y: -74)

                LeafShape()
                    .fill(Color(red: 0.26, green: 0.74, blue: 0.36))
                    .frame(width: 40, height: 18)
                    .rotationEffect(.degrees(-75))
                    .offset(x: -6, y: -66)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
    }
}

struct LeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.midY),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}

// MARK: - 2. Growing Plant / Sprout Graphic

struct GrowingSproutGraphic: View {
    let progress: Double
    let accentColor: Color
    let isRunning: Bool

    var body: some View {
        let stage = max(0.08, progress)
        let stemHeight = 28 + CGFloat(stage * 78)

        ZStack {
            // Soft background ring
            Circle()
                .fill(Color.green.opacity(0.08))
                .frame(width: 240, height: 240)

            Circle()
                .trim(from: 0, to: max(0.01, progress))
                .stroke(Color.green.opacity(0.65), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 240, height: 240)

            // Terracotta pot
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.78, green: 0.42, blue: 0.27))
                    .frame(width: 112, height: 18)

                PotTrapezoid()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.72, green: 0.36, blue: 0.22), Color(red: 0.56, green: 0.26, blue: 0.16)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 96, height: 54)
            }
            .offset(y: 42)

            // Soil mound
            Ellipse()
                .fill(Color(red: 0.30, green: 0.20, blue: 0.13))
                .frame(width: 98, height: 16)
                .offset(y: 8)

            // Growing stem
            Capsule()
                .fill(Color(red: 0.20, green: 0.62, blue: 0.30))
                .frame(width: 8, height: stemHeight)
                .offset(y: 8 - (stemHeight / 2))

            // Left leaf appears after 15%
            if stage > 0.12 {
                LeafShape()
                    .fill(Color(red: 0.24, green: 0.72, blue: 0.34))
                    .frame(width: CGFloat(30 + stage * 28), height: CGFloat(16 + stage * 12))
                    .rotationEffect(.degrees(-28))
                    .offset(x: -22 - CGFloat(stage * 8), y: 8 - stemHeight * 0.65)
            }

            // Right leaf appears after 28%
            if stage > 0.25 {
                LeafShape()
                    .fill(Color(red: 0.18, green: 0.64, blue: 0.28))
                    .frame(width: CGFloat(30 + stage * 28), height: CGFloat(16 + stage * 12))
                    .scaleEffect(x: -1, y: 1)
                    .rotationEffect(.degrees(28))
                    .offset(x: 22 + CGFloat(stage * 8), y: 8 - stemHeight * 0.78)
            }

            // Bloom flower appears above 72%
            if stage > 0.72 {
                let bloomScale = min(1.0, (stage - 0.72) / 0.28)
                ZStack {
                    ForEach(0..<6, id: \.self) { index in
                        Ellipse()
                            .fill(accentColor.opacity(0.9))
                            .frame(width: 18, height: 28)
                            .offset(y: -14)
                            .rotationEffect(.degrees(Double(index) * 60))
                    }
                    Circle()
                        .fill(Color.yellow)
                        .frame(width: 16, height: 16)
                }
                .scaleEffect(bloomScale)
                .offset(y: 8 - stemHeight - 4)
            }
        }
        .offset(y: -30)
    }
}

struct PotTrapezoid: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - 14, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + 14, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - 3. Sand Hourglass Graphic

struct SandHourglassGraphic: View {
    let progress: Double
    let accentColor: Color
    let isRunning: Bool

    var body: some View {
        let remainingFraction = max(0.0, 1.0 - progress)
        let filledFraction = min(1.0, progress)

        ZStack {
            // Subtle progress aura
            Circle()
                .stroke(accentColor.opacity(0.14), lineWidth: 6)
                .frame(width: 244, height: 244)

            VStack(spacing: 0) {
                // Top wood cap
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.primary.opacity(0.85))
                    .frame(width: 132, height: 12)

                // Glass body
                ZStack {
                    HourglassOutline()
                        .fill(Color.primary.opacity(0.05))

                    // Top bulb remaining sand
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Rectangle()
                            .fill(accentColor.opacity(0.85))
                            .frame(height: CGFloat(remainingFraction) * 74)
                    }
                    .frame(height: 76)
                    .offset(y: -38)
                    .mask(HourglassOutline())

                    // Bottom bulb accumulated sand
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Rectangle()
                            .fill(accentColor)
                            .frame(height: CGFloat(filledFraction) * 74)
                    }
                    .frame(height: 76)
                    .offset(y: 38)
                    .mask(HourglassOutline())

                    // Falling sand stream
                    if isRunning && remainingFraction > 0.01 {
                        Rectangle()
                            .fill(accentColor)
                            .frame(width: 3, height: 74)
                            .offset(y: 36)
                    }

                    HourglassOutline()
                        .stroke(Color.primary.opacity(0.55), lineWidth: 3)
                }
                .frame(width: 112, height: 156)

                // Bottom wood cap
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.primary.opacity(0.85))
                    .frame(width: 132, height: 12)
            }
            .offset(y: -34)
        }
    }
}

struct HourglassOutline: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midX = rect.midX
        let midY = rect.midY
        path.move(to: CGPoint(x: rect.minX + 6, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - 6, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: midX + 6, y: midY),
            control1: CGPoint(x: rect.maxX - 4, y: midY - 28),
            control2: CGPoint(x: midX + 18, y: midY - 12)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX - 6, y: rect.maxY),
            control1: CGPoint(x: midX + 18, y: midY + 12),
            control2: CGPoint(x: rect.maxX - 4, y: midY + 28)
        )
        path.addLine(to: CGPoint(x: rect.minX + 6, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: midX - 6, y: midY),
            control1: CGPoint(x: rect.minX + 4, y: midY + 28),
            control2: CGPoint(x: midX - 18, y: midY + 12)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + 6, y: rect.minY),
            control1: CGPoint(x: midX - 18, y: midY - 12),
            control2: CGPoint(x: rect.minX + 4, y: midY - 28)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - 4. Study Orbit Ring Graphic

struct StudyOrbitRingGraphic: View {
    let progress: Double
    let accentColor: Color
    let isRunning: Bool

    var body: some View {
        let angle = Angle(degrees: progress * 360 - 90)
        let radius: CGFloat = 108

        ZStack {
            // Subtle tick marks
            ForEach(0..<60, id: \.self) { tick in
                Capsule()
                    .fill(tick % 5 == 0 ? Color.primary.opacity(0.28) : Color.primary.opacity(0.10))
                    .frame(width: tick % 5 == 0 ? 2.5 : 1.5, height: tick % 5 == 0 ? 10 : 5)
                    .offset(y: -124)
                    .rotationEffect(.degrees(Double(tick) * 6))
            }

            // Track ring
            Circle()
                .stroke(accentColor.opacity(0.15), lineWidth: 16)
                .frame(width: radius * 2, height: radius * 2)

            // Progress arc
            Circle()
                .trim(from: 0, to: max(0.005, progress))
                .stroke(
                    LinearGradient(
                        colors: [accentColor.opacity(0.65), accentColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: radius * 2, height: radius * 2)

            // Orbiting glow dot
            Circle()
                .fill(Color.white)
                .frame(width: 12, height: 12)
                .overlay(Circle().stroke(accentColor, lineWidth: 3))
                .shadow(color: accentColor.opacity(0.6), radius: isRunning ? 8 : 3)
                .offset(
                    x: cos(angle.radians) * radius,
                    y: sin(angle.radians) * radius
                )
        }
    }
}

// MARK: - 5. Warm Study Candle Graphic

struct StudyCandleGraphic: View {
    let progress: Double
    let accentColor: Color
    let isRunning: Bool

    @State private var flicker = false

    var body: some View {
        let remaining = max(0.12, 1.0 - progress)
        let candleHeight = CGFloat(remaining * 108)
        let baseTopY: CGFloat = 56
        let candleTopY = baseTopY - candleHeight

        ZStack {
            // Subtle progress aura ring
            Circle()
                .stroke(accentColor.opacity(0.14), lineWidth: 6)
                .frame(width: 244, height: 244)

            Circle()
                .trim(from: 0, to: max(0.01, progress))
                .stroke(Color.orange.opacity(0.55), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 244, height: 244)

            // Candle holder plate
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.primary.opacity(0.75))
                .frame(width: 112, height: 12)
                .offset(y: baseTopY + 6)

            // Candle wax body
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.99, green: 0.94, blue: 0.84), Color(red: 0.94, green: 0.84, blue: 0.68)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 68, height: candleHeight)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.orange.opacity(0.22), lineWidth: 1)
                )
                .offset(y: baseTopY - candleHeight / 2)

            // Melted wax pool at top edge
            Ellipse()
                .fill(Color(red: 1.0, green: 0.90, blue: 0.72))
                .frame(width: 64, height: 14)
                .offset(y: candleTopY + 3)

            // Wick
            RoundedRectangle(cornerRadius: 1.5)
                .fill(Color.primary.opacity(0.85))
                .frame(width: 3, height: 14)
                .offset(y: candleTopY - 6)

            // Warm halo & animated flame
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.orange.opacity(isRunning ? 0.42 : 0.20), Color.clear],
                            center: .center,
                            startRadius: 4,
                            endRadius: flicker && isRunning ? 56 : 46
                        )
                    )
                    .frame(width: 112, height: 112)

                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [Color.yellow, Color.orange, accentColor],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 22, height: isRunning && flicker ? 36 : 32)
                    .scaleEffect(x: isRunning && flicker ? 0.94 : 1.04, y: 1.0)
                    .shadow(color: .orange.opacity(0.55), radius: 10)

                Ellipse()
                    .fill(Color.white.opacity(0.85))
                    .frame(width: 9, height: 14)
                    .offset(y: 4)
            }
            .offset(y: candleTopY - 26)
        }
        .offset(y: -30)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                flicker = true
            }
        }
    }
}
