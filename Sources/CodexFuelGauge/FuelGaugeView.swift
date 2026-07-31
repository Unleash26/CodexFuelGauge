import AppKit

final class FuelGaugeView: NSView {
    static let segmentCount = 5

    var remainingPercent: Double? {
        didSet { needsDisplay = true }
    }

    override var isOpaque: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        let metrics = GaugeMetrics(bounds: bounds)
        for index in 0..<Self.segmentCount {
            let segmentRect = metrics.segmentRect(at: index)
            drawSegmentBackground(in: segmentRect)
            drawSegmentFill(in: segmentRect, index: index)
        }
    }

    private func drawSegmentBackground(in rect: NSRect) {
        let path = NSBezierPath(roundedRect: rect, xRadius: 1.5, yRadius: 1.5)
        NSColor.black.withAlphaComponent(0.35).setFill()
        path.fill()

        NSColor.white.withAlphaComponent(0.24).setStroke()
        path.lineWidth = 0.7
        path.stroke()
    }

    private func drawSegmentFill(in rect: NSRect, index: Int) {
        guard let remainingPercent else {
            let inset = rect.insetBy(dx: 1.3, dy: 1.3)
            let path = NSBezierPath(roundedRect: inset, xRadius: 1, yRadius: 1)
            NSColor.systemGray.withAlphaComponent(0.6).setFill()
            path.fill()
            return
        }

        let fraction = Self.fillFraction(forSegment: index, remainingPercent: remainingPercent)
        guard fraction > 0 else { return }

        let inset = rect.insetBy(dx: 1.3, dy: 1.3)
        let fillHeight = max(1, inset.height * fraction)
        let fillRect = NSRect(x: inset.minX, y: inset.minY, width: inset.width, height: fillHeight)
        let path = NSBezierPath(roundedRect: fillRect, xRadius: 1, yRadius: 1)
        Self.fuelColor(for: remainingPercent).setFill()
        path.fill()
    }

    nonisolated static func fillFraction(forSegment index: Int, remainingPercent: Double) -> Double {
        let clamped = min(max(remainingPercent, 0), 100)
        let segmentStart = Double(index) * 20
        return min(max((clamped - segmentStart) / 20, 0), 1)
    }

    static func fuelColor(for remainingPercent: Double) -> NSColor {
        switch remainingPercent {
        case ..<20:
            .systemRed
        case ..<40:
            .systemOrange
        case ..<60:
            .systemYellow
        default:
            .systemGreen
        }
    }
}

@MainActor
private struct GaugeMetrics {
    private let bounds: NSRect
    private let spacing: CGFloat = 3

    init(bounds: NSRect) {
        self.bounds = bounds
    }

    func segmentRect(at index: Int) -> NSRect {
        let totalSpacing = spacing * CGFloat(FuelGaugeView.segmentCount - 1)
        let segmentHeight = (bounds.height - totalSpacing) / CGFloat(FuelGaugeView.segmentCount)
        return NSRect(
            x: bounds.minX,
            y: bounds.minY + CGFloat(index) * (segmentHeight + spacing),
            width: bounds.width,
            height: segmentHeight
        )
    }
}
