import AppKit

@main
@MainActor
struct ReadmePreviewRenderer {
    private static let canvasSize = NSSize(width: 1600, height: 900)
    private static let menuBarHeight: CGFloat = 28
    private static let samplePercent = 18.0

    static func main() throws {
        let destination = URL(
            fileURLWithPath: CommandLine.arguments.dropFirst().first
                ?? "Docs/images/codex-fuel-gauge-preview.png"
        )
        let image = NSImage(size: canvasSize)
        image.lockFocus()
        drawPreview()
        image.unlockFocus()

        guard
            let tiff = image.tiffRepresentation,
            let bitmap = NSBitmapImageRep(data: tiff),
            let png = bitmap.representation(using: .png, properties: [:])
        else {
            throw PreviewRenderError.pngEncodingFailed
        }

        try FileManager.default.createDirectory(
            at: destination.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try png.write(to: destination)
        print("Rendered: \(destination.path)")
    }

    private static func drawPreview() {
        let bounds = NSRect(origin: .zero, size: canvasSize)
        let background = NSGradient(
            starting: NSColor(calibratedRed: 0.012, green: 0.016, blue: 0.03, alpha: 1),
            ending: NSColor(calibratedRed: 0.025, green: 0.012, blue: 0.035, alpha: 1)
        )
        background?.draw(in: bounds, angle: 0)

        drawBackdrop(in: bounds)
        drawGauge()
        drawMenuBar(in: bounds)
        drawCopy()
    }

    private static func drawBackdrop(in bounds: NSRect) {
        let contentBounds = NSRect(
            x: bounds.minX,
            y: bounds.minY,
            width: bounds.width,
            height: bounds.height - menuBarHeight
        )
        let horizon = contentBounds.minY + contentBounds.height * 0.36
        let glow = NSGradient(
            starting: NSColor(calibratedRed: 0.12, green: 0.035, blue: 0.11, alpha: 0.18),
            ending: .clear
        )
        glow?.draw(
            in: NSRect(x: 0, y: horizon - 150, width: 1380, height: 300),
            angle: 90
        )

        let gridColor = NSColor(calibratedRed: 0.44, green: 0.16, blue: 0.45, alpha: 0.2)
        for offset in stride(from: -200, through: 1560, by: 68) {
            let path = NSBezierPath()
            path.move(to: NSPoint(x: CGFloat(offset), y: contentBounds.minY))
            path.curve(
                to: NSPoint(x: CGFloat(offset) + 250, y: horizon),
                controlPoint1: NSPoint(x: CGFloat(offset), y: horizon * 0.36),
                controlPoint2: NSPoint(x: CGFloat(offset) + 100, y: horizon * 0.9)
            )
            path.lineWidth = 0.6
            gridColor.setStroke()
            path.stroke()
        }

        for offset in stride(from: 0, through: 10, by: 1) {
            let y = contentBounds.minY + CGFloat(offset) * 38
            let path = NSBezierPath()
            path.move(to: NSPoint(x: 0, y: y))
            path.curve(
                to: NSPoint(x: 1275, y: horizon),
                controlPoint1: NSPoint(x: 420, y: y + 6),
                controlPoint2: NSPoint(x: 960, y: horizon - 10)
            )
            path.lineWidth = 0.45
            gridColor.withAlphaComponent(0.12 + CGFloat(offset) * 0.01).setStroke()
            path.stroke()
        }
    }

    private static func drawMenuBar(in bounds: NSRect) {
        let menuBar = NSRect(
            x: bounds.minX,
            y: bounds.maxY - menuBarHeight,
            width: bounds.width,
            height: menuBarHeight
        )
        NSColor.black.withAlphaComponent(0.7).setFill()
        NSBezierPath(rect: menuBar).fill()

        let divider = NSBezierPath()
        divider.move(to: NSPoint(x: menuBar.minX, y: menuBar.minY))
        divider.line(to: NSPoint(x: menuBar.maxX, y: menuBar.minY))
        divider.lineWidth = 0.5
        NSColor.white.withAlphaComponent(0.18).setStroke()
        divider.stroke()

        drawText(
            "●  CODEX FUEL GAUGE",
            at: NSPoint(x: 28, y: menuBar.minY + 8),
            font: .monospacedSystemFont(ofSize: 10, weight: .medium),
            color: NSColor.white.withAlphaComponent(0.64)
        )
        drawText(
            "WEEKLY RESERVE MONITOR",
            at: NSPoint(x: 1270, y: menuBar.minY + 8),
            font: .monospacedSystemFont(ofSize: 10, weight: .medium),
            color: NSColor.white.withAlphaComponent(0.42)
        )
    }

    private static func drawCopy() {
        drawText(
            "Weekly quota,\nalways at a glance.",
            at: NSPoint(x: 104, y: 590),
            font: .systemFont(ofSize: 54, weight: .bold),
            color: NSColor(calibratedWhite: 0.94, alpha: 1),
            lineSpacing: 5
        )
        drawText(
            "A full-height, click-through sight glass for CodexBar.",
            at: NSPoint(x: 108, y: 475),
            font: .systemFont(ofSize: 18, weight: .regular),
            color: NSColor(calibratedWhite: 0.65, alpha: 1)
        )

        let cardRect = NSRect(x: 104, y: 218, width: 436, height: 150)
        let card = NSBezierPath(roundedRect: cardRect, xRadius: 14, yRadius: 14)
        NSColor.black.withAlphaComponent(0.38).setFill()
        card.fill()
        card.lineWidth = 0.8
        NSColor.white.withAlphaComponent(0.16).setStroke()
        card.stroke()

        drawText(
            "EXAMPLE REMAINING",
            at: NSPoint(x: cardRect.minX + 26, y: cardRect.maxY - 40),
            font: .monospacedSystemFont(ofSize: 11, weight: .medium),
            color: NSColor(calibratedWhite: 0.58, alpha: 1)
        )
        drawText(
            "18%",
            at: NSPoint(x: cardRect.minX + 25, y: cardRect.minY + 30),
            font: .monospacedSystemFont(ofSize: 54, weight: .bold),
            color: NSColor(calibratedRed: 1.0, green: 0.28, blue: 0.1, alpha: 1)
        )
        drawText(
            "REAL VALUE · NO CLICKS BLOCKED",
            at: NSPoint(x: cardRect.minX + 188, y: cardRect.minY + 49),
            font: .monospacedSystemFont(ofSize: 10, weight: .medium),
            color: NSColor(calibratedWhite: 0.54, alpha: 1)
        )
    }

    private static func drawGauge() {
        let gaugeFrame = NSRect(
            x: canvasSize.width - 54,
            y: 0,
            width: 54,
            height: canvasSize.height - menuBarHeight
        )
        let gauge = FuelGaugeView(frame: NSRect(origin: .zero, size: gaugeFrame.size))
        gauge.remainingPercent = samplePercent
        let context = NSGraphicsContext.current?.cgContext
        context?.saveGState()
        context?.translateBy(x: gaugeFrame.minX, y: gaugeFrame.minY)
        gauge.draw(gauge.bounds)
        context?.restoreGState()
    }

    private static func drawText(
        _ value: String,
        at point: NSPoint,
        font: NSFont,
        color: NSColor,
        lineSpacing: CGFloat = 0
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = lineSpacing
        value.draw(
            at: point,
            withAttributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: paragraph
            ]
        )
    }
}

private enum PreviewRenderError: Error {
    case pngEncodingFailed
}
