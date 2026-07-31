import AppKit

final class FuelGaugeView: NSView {
    static let majorInterval = 20

    struct ReagentColorComponents: Equatable, Sendable {
        let red: Double
        let green: Double
        let blue: Double
    }

    private enum Presentation {
        static let pulseDuration: TimeInterval = 0.6
        static let dimDelay: TimeInterval = 3.2
        static let dimTransition: TimeInterval = 0.35
        static let settledOpacity: CGFloat = 0.72

        static var totalDuration: TimeInterval { dimDelay + dimTransition }
    }

    private struct PresentationState {
        let opacity: CGFloat
        let pulseIntensity: CGFloat
        let pulsePhase: CGFloat
    }

    private var presentationStartedAt: Date?
    private var presentationTimer: Timer?

    var remainingPercent: Double? {
        didSet {
            if oldValue != remainingPercent {
                beginTransientPresentation()
            }
            needsDisplay = true
        }
    }

    override var isOpaque: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        let presentation = presentationState
        let graphicsContext = NSGraphicsContext.current?.cgContext
        graphicsContext?.saveGState()
        graphicsContext?.setAlpha(presentation.opacity)
        defer { graphicsContext?.restoreGState() }

        let metrics = GaugeMetrics(bounds: bounds)
        let percent = remainingPercent.map(Self.clampedPercent)
        let reagentColor = nsColor(for: Self.reagentColorComponents(for: percent ?? 100))
        drawScale(using: metrics)
        drawSightGlass(using: metrics, accentColor: reagentColor)

        guard let percent else {
            drawUnavailableState(using: metrics)
            return
        }

        drawReagent(
            percent: percent,
            using: metrics,
            pulseIntensity: presentation.pulseIntensity,
            pulsePhase: presentation.pulsePhase,
            accentColor: reagentColor
        )
        drawLiveReadout(percent: percent, using: metrics, accentColor: reagentColor)
    }

    nonisolated static func clampedPercent(_ value: Double) -> Double {
        min(max(value, 0), 100)
    }

    nonisolated static func fillFraction(remainingPercent: Double) -> Double {
        clampedPercent(remainingPercent) / 100
    }

    nonisolated static func displayPercent(for remainingPercent: Double) -> String {
        "\(Int(clampedPercent(remainingPercent).rounded()))%"
    }

    nonisolated static func reagentColorComponents(for remainingPercent: Double) -> ReagentColorComponents {
        let stops: [(percent: Double, color: ReagentColorComponents)] = [
            (0, ReagentColorComponents(red: 0.74, green: 0.0, blue: 0.1)),
            (10, ReagentColorComponents(red: 1.0, green: 0.11, blue: 0.12)),
            (25, ReagentColorComponents(red: 1.0, green: 0.48, blue: 0.0)),
            (45, ReagentColorComponents(red: 0.78, green: 1.0, blue: 0.0)),
            (65, ReagentColorComponents(red: 0.0, green: 0.91, blue: 0.48)),
            (100, ReagentColorComponents(red: 0.0, green: 0.78, blue: 1.0))
        ]
        let clamped = clampedPercent(remainingPercent)

        var lower = stops[0]
        for upper in stops.dropFirst() {
            guard clamped <= upper.percent else {
                lower = upper
                continue
            }

            let progress = (clamped - lower.percent) / (upper.percent - lower.percent)
            return ReagentColorComponents(
                red: lower.color.red + (upper.color.red - lower.color.red) * progress,
                green: lower.color.green + (upper.color.green - lower.color.green) * progress,
                blue: lower.color.blue + (upper.color.blue - lower.color.blue) * progress
            )
        }

        return stops[stops.count - 1].color
    }

    nonisolated static func liveReadoutLabelOffset(for remainingPercent: Double) -> CGFloat {
        let clamped = clampedPercent(remainingPercent)
        let nearestMajor = (clamped / 20).rounded() * 20
        let distance = clamped - nearestMajor

        guard abs(distance) <= 1.5 else { return 0 }
        if nearestMajor <= 0 { return 9 }
        if nearestMajor >= 100 { return -9 }
        return distance <= 0 ? -9 : 9
    }

    nonisolated static func reagentPulseIntensity(after elapsed: TimeInterval) -> CGFloat {
        guard elapsed >= 0, elapsed <= 0.6 else { return 0 }
        return CGFloat(sin(.pi * elapsed / 0.6))
    }

    nonisolated static func ambientOpacity(after elapsed: TimeInterval) -> CGFloat {
        guard elapsed > 3.2 else { return 1 }
        let progress = min(max((elapsed - 3.2) / 0.35, 0), 1)
        return 1 - (1 - 0.72) * CGFloat(progress)
    }

    private func drawScale(using metrics: GaugeMetrics) {
        let tickEndX = metrics.housingRect.minX - 1

        for value in 0...100 {
            let isMajor = value.isMultiple(of: Self.majorInterval)
            let isMidpoint = value.isMultiple(of: 10)
            let isFivePercent = value.isMultiple(of: 5)
            let length: CGFloat = isMajor ? 8 : (isMidpoint ? 5.5 : (isFivePercent ? 3.75 : 2.25))
            let alpha: CGFloat = isMajor ? 0.82 : (isMidpoint ? 0.58 : (isFivePercent ? 0.42 : 0.26))
            let y = metrics.y(for: Double(value))

            let tick = NSBezierPath()
            tick.move(to: NSPoint(x: tickEndX - length, y: y))
            tick.line(to: NSPoint(x: tickEndX, y: y))
            tick.lineWidth = isMajor ? 1 : 0.65
            NSColor(calibratedWhite: 0.83, alpha: alpha).setStroke()
            tick.stroke()

            guard isMajor else { continue }
            drawStaticLabel("\(value)%", centeredAt: y, using: metrics, tickStartX: tickEndX - length)
        }
    }

    private func drawStaticLabel(_ value: String, centeredAt y: CGFloat, using metrics: GaugeMetrics, tickStartX: CGFloat) {
        let font = NSFont.monospacedSystemFont(ofSize: 9.5, weight: .medium)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor(calibratedWhite: 0.74, alpha: 0.82)
        ]
        let size = value.size(withAttributes: attributes)
        let labelY = min(
            max(y - size.height / 2, metrics.bounds.minY + 1),
            metrics.bounds.maxY - size.height - 1
        )
        let labelX = max(metrics.bounds.minX, tickStartX - 4 - size.width)
        value.draw(at: NSPoint(x: labelX, y: labelY), withAttributes: attributes)
    }

    private func drawSightGlass(using metrics: GaugeMetrics, accentColor: NSColor) {
        let housing = NSBezierPath(roundedRect: metrics.housingRect, xRadius: 2.5, yRadius: 2.5)
        NSColor(calibratedWhite: 0.035, alpha: 0.94).setFill()
        housing.fill()
        housing.lineWidth = 0.8
        NSColor(calibratedWhite: 0.7, alpha: 0.42).setStroke()
        housing.stroke()

        let glass = NSBezierPath(roundedRect: metrics.glassRect, xRadius: 2.2, yRadius: 2.2)
        NSColor(calibratedRed: 0.015, green: 0.12, blue: 0.16, alpha: 0.75).setFill()
        glass.fill()
        glass.lineWidth = 0.8
        accentColor.withAlphaComponent(0.42).setStroke()
        glass.stroke()

        drawGlassReflections(in: metrics.glassRect, accentColor: accentColor)
        drawEndCap(in: metrics.topCapRect)
        drawEndCap(in: metrics.bottomCapRect)
    }

    private func drawGlassReflections(in glassRect: NSRect, accentColor: NSColor) {
        let leftReflection = NSBezierPath()
        leftReflection.move(to: NSPoint(x: glassRect.minX + 1.4, y: glassRect.minY + 2))
        leftReflection.line(to: NSPoint(x: glassRect.minX + 1.4, y: glassRect.maxY - 2))
        leftReflection.lineWidth = 1.05
        lightened(accentColor, by: 0.35).withAlphaComponent(0.42).setStroke()
        leftReflection.stroke()

        let rightReflection = NSBezierPath()
        rightReflection.move(to: NSPoint(x: glassRect.maxX - 1.35, y: glassRect.minY + 2))
        rightReflection.line(to: NSPoint(x: glassRect.maxX - 1.35, y: glassRect.maxY - 2))
        rightReflection.lineWidth = 0.65
        NSColor(calibratedWhite: 0.9, alpha: 0.22).setStroke()
        rightReflection.stroke()
    }

    private func drawEndCap(in rect: NSRect) {
        let cap = NSBezierPath(roundedRect: rect, xRadius: 1.5, yRadius: 1.5)
        NSColor(calibratedWhite: 0.1, alpha: 0.98).setFill()
        cap.fill()
        cap.lineWidth = 0.75
        NSColor(calibratedWhite: 0.72, alpha: 0.54).setStroke()
        cap.stroke()

        let screwRadius: CGFloat = 1.15
        for x in [rect.minX + 2.8, rect.maxX - 2.8] {
            let screwRect = NSRect(x: x - screwRadius, y: rect.midY - screwRadius, width: screwRadius * 2, height: screwRadius * 2)
            let screw = NSBezierPath(ovalIn: screwRect)
            NSColor(calibratedWhite: 0.08, alpha: 1).setFill()
            screw.fill()
            NSColor(calibratedWhite: 0.72, alpha: 0.5).setStroke()
            screw.stroke()
        }
    }

    private func drawReagent(
        percent: Double,
        using metrics: GaugeMetrics,
        pulseIntensity: CGFloat,
        pulsePhase: CGFloat,
        accentColor: NSColor
    ) {
        let fraction = Self.fillFraction(remainingPercent: percent)
        guard fraction > 0 else { return }

        let fillHeight = max(1, metrics.innerGlassRect.height * fraction)
        let fillRect = NSRect(
            x: metrics.innerGlassRect.minX,
            y: metrics.innerGlassRect.minY,
            width: metrics.innerGlassRect.width,
            height: fillHeight
        )
        let fill = NSBezierPath(roundedRect: fillRect, xRadius: 1.5, yRadius: 1.5)
        let gradient = NSGradient(
            starting: darkened(accentColor, by: 0.62).withAlphaComponent(0.94),
            ending: lightened(accentColor, by: 0.06).withAlphaComponent(0.98)
        )
        gradient?.draw(in: fill, angle: 90)

        fill.lineWidth = 1.5
        lightened(accentColor, by: 0.22).withAlphaComponent(0.5).setStroke()
        fill.stroke()

        let meniscusRect = NSRect(
            x: fillRect.minX - 0.1,
            y: fillRect.maxY - 1.7,
            width: fillRect.width + 0.2,
            height: 3.4
        )
        let meniscus = NSBezierPath(ovalIn: meniscusRect)
        lightened(accentColor, by: 0.25).withAlphaComponent(0.98).setFill()
        meniscus.fill()
        meniscus.lineWidth = 0.75
        lightened(accentColor, by: 0.52).withAlphaComponent(1).setStroke()
        meniscus.stroke()

        drawMeniscusGlow(around: meniscusRect, intensity: pulseIntensity, accentColor: accentColor)
        drawMicroBubbles(
            in: fillRect,
            pulseIntensity: pulseIntensity,
            pulsePhase: pulsePhase,
            accentColor: accentColor
        )
    }

    private func drawMeniscusGlow(around rect: NSRect, intensity: CGFloat, accentColor: NSColor) {
        guard intensity > 0 else { return }
        let glowRect = rect.insetBy(dx: -1.1 - intensity, dy: -0.55 - intensity * 0.5)
        let glow = NSBezierPath(ovalIn: glowRect)
        glow.lineWidth = 1 + intensity * 1.5
        lightened(accentColor, by: 0.25).withAlphaComponent(0.28 * intensity).setStroke()
        glow.stroke()
    }

    private func drawMicroBubbles(
        in fillRect: NSRect,
        pulseIntensity: CGFloat,
        pulsePhase: CGFloat,
        accentColor: NSColor
    ) {
        guard fillRect.height > 20 else { return }
        let bubbles: [(CGFloat, CGFloat, CGFloat)] = [
            (0.37, 0.34, 1.05),
            (0.66, 0.61, 0.72),
            (0.48, 0.78, 0.55)
        ]

        for (xFraction, yFraction, radius) in bubbles {
            let rise = min(3.6, pulsePhase * 4.5) * (0.55 + yFraction * 0.45)
            let center = NSPoint(
                x: fillRect.minX + fillRect.width * xFraction,
                y: min(fillRect.maxY - 2, fillRect.minY + fillRect.height * yFraction + rise)
            )
            let animatedRadius = radius + pulseIntensity * 0.28
            let bubble = NSBezierPath(
                ovalIn: NSRect(
                    x: center.x - animatedRadius,
                    y: center.y - animatedRadius,
                    width: animatedRadius * 2,
                    height: animatedRadius * 2
                )
            )
            bubble.lineWidth = 0.55
            lightened(accentColor, by: 0.48).withAlphaComponent(0.64 + pulseIntensity * 0.2).setStroke()
            bubble.stroke()
        }
    }

    private func drawLiveReadout(percent: Double, using metrics: GaugeMetrics, accentColor: NSColor) {
        let readoutY = metrics.y(for: percent)
        let pointerTipX = metrics.glassRect.minX - 1.5
        let pointerBaseX = pointerTipX - 5.5
        let pointer = NSBezierPath()
        pointer.move(to: NSPoint(x: pointerTipX, y: readoutY))
        pointer.line(to: NSPoint(x: pointerBaseX, y: readoutY + 3.5))
        pointer.line(to: NSPoint(x: pointerBaseX, y: readoutY - 3.5))
        pointer.close()
        lightened(accentColor, by: 0.18).withAlphaComponent(0.98).setFill()
        pointer.fill()

        let value = Self.displayPercent(for: percent)
        let font = NSFont.monospacedSystemFont(ofSize: 12, weight: .semibold)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: lightened(accentColor, by: 0.18)
        ]
        let size = value.size(withAttributes: attributes)
        let preferredLabelCenterY = readoutY + Self.liveReadoutLabelOffset(for: percent)
        let labelCenterY = min(
            max(preferredLabelCenterY, metrics.bounds.minY + size.height / 2 + 1),
            metrics.bounds.maxY - size.height / 2 - 1
        )
        drawReadoutLeader(from: readoutY, to: labelCenterY, x: pointerBaseX - 1, accentColor: accentColor)

        let labelY = labelCenterY - size.height / 2
        let labelX = max(metrics.bounds.minX, pointerBaseX - 5 - size.width)
        value.draw(at: NSPoint(x: labelX, y: labelY), withAttributes: attributes)
    }

    private func drawReadoutLeader(
        from readoutY: CGFloat,
        to labelY: CGFloat,
        x: CGFloat,
        accentColor: NSColor
    ) {
        guard abs(readoutY - labelY) > 0.5 else { return }
        let leader = NSBezierPath()
        leader.move(to: NSPoint(x: x, y: readoutY))
        leader.line(to: NSPoint(x: x, y: labelY))
        leader.lineWidth = 0.6
        lightened(accentColor, by: 0.18).withAlphaComponent(0.7).setStroke()
        leader.stroke()
    }

    private func drawUnavailableState(using metrics: GaugeMetrics) {
        let dashes = NSBezierPath()
        let centerY = metrics.y(for: 50)
        dashes.move(to: NSPoint(x: metrics.innerGlassRect.minX + 2, y: centerY))
        dashes.line(to: NSPoint(x: metrics.innerGlassRect.maxX - 2, y: centerY))
        dashes.lineWidth = 1
        NSColor.systemGray.withAlphaComponent(0.55).setStroke()
        dashes.stroke()
    }

    private var presentationState: PresentationState {
        guard let presentationStartedAt else {
            return PresentationState(opacity: 1, pulseIntensity: 0, pulsePhase: 0)
        }

        let elapsed = max(0, Date().timeIntervalSince(presentationStartedAt))
        return PresentationState(
            opacity: Self.ambientOpacity(after: elapsed),
            pulseIntensity: Self.reagentPulseIntensity(after: elapsed),
            pulsePhase: CGFloat(min(max(elapsed / Presentation.pulseDuration, 0), 1))
        )
    }

    private var presentationElapsed: TimeInterval {
        guard let presentationStartedAt else { return 0 }
        return max(0, Date().timeIntervalSince(presentationStartedAt))
    }

    private func beginTransientPresentation() {
        presentationStartedAt = Date()
        presentationTimer?.invalidate()
        presentationTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] timer in
            guard self != nil else {
                timer.invalidate()
                return
            }

            Task { @MainActor [weak self] in
                self?.advancePresentation()
            }
        }
        presentationTimer?.tolerance = 0.02
    }

    private func advancePresentation() {
        needsDisplay = true
        guard presentationElapsed >= Presentation.totalDuration else { return }
        presentationTimer?.invalidate()
        presentationTimer = nil
    }

    private func nsColor(for components: ReagentColorComponents) -> NSColor {
        NSColor(
            red: components.red,
            green: components.green,
            blue: components.blue,
            alpha: 1
        )
    }

    private func lightened(_ color: NSColor, by fraction: CGFloat) -> NSColor {
        color.blended(withFraction: fraction, of: .white) ?? color
    }

    private func darkened(_ color: NSColor, by fraction: CGFloat) -> NSColor {
        color.blended(withFraction: fraction, of: .black) ?? color
    }
}

@MainActor
private struct GaugeMetrics {
    let bounds: NSRect

    private let capHeight: CGFloat = 7
    private let housingWidth: CGFloat = 15
    private let glassInset: CGFloat = 2

    init(bounds: NSRect) {
        self.bounds = bounds
    }

    var housingRect: NSRect {
        NSRect(
            x: bounds.maxX - housingWidth,
            y: bounds.minY + capHeight,
            width: housingWidth,
            height: max(1, bounds.height - capHeight * 2)
        )
    }

    var glassRect: NSRect {
        housingRect.insetBy(dx: 1.35, dy: 1.2)
    }

    var innerGlassRect: NSRect {
        glassRect.insetBy(dx: glassInset, dy: glassInset)
    }

    var topCapRect: NSRect {
        NSRect(
            x: housingRect.minX - 1,
            y: bounds.maxY - capHeight,
            width: housingRect.width + 1,
            height: capHeight
        )
    }

    var bottomCapRect: NSRect {
        NSRect(
            x: housingRect.minX - 1,
            y: bounds.minY,
            width: housingRect.width + 1,
            height: capHeight
        )
    }

    func y(for percent: Double) -> CGFloat {
        let clamped = FuelGaugeView.clampedPercent(percent)
        return innerGlassRect.minY + innerGlassRect.height * CGFloat(clamped / 100)
    }
}
