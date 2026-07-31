import AppKit

@MainActor
final class GaugePanelController {
    private enum Layout {
        static let width: CGFloat = 54
    }

    private let panel: NSPanel
    private let gaugeView: FuelGaugeView

    init(screen: NSScreen) {
        let frame = Self.panelFrame(for: screen)
        gaugeView = FuelGaugeView(frame: NSRect(origin: .zero, size: frame.size))

        panel = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false,
            screen: screen
        )
        panel.contentView = gaugeView
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.level = .screenSaver
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary,
            .ignoresCycle
        ]
        panel.orderFrontRegardless()
    }

    func update(_ snapshot: CodexUsageSnapshot) {
        gaugeView.remainingPercent = snapshot.remainingPercent
    }

    func close() {
        panel.close()
    }

    private static func panelFrame(for screen: NSScreen) -> NSRect {
        let screenFrame = screen.frame
        let visibleTop = min(max(screen.visibleFrame.maxY, screenFrame.minY), screenFrame.maxY)
        return NSRect(
            x: screenFrame.maxX - Layout.width,
            y: screenFrame.minY,
            width: Layout.width,
            height: max(1, visibleTop - screenFrame.minY)
        )
    }
}
