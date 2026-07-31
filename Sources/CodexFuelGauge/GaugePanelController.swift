import AppKit

@MainActor
final class GaugePanelController {
    private enum Layout {
        static let width: CGFloat = 8
        static let height: CGFloat = 120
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
        NSRect(
            x: screen.frame.maxX - Layout.width,
            y: screen.frame.midY - Layout.height / 2,
            width: Layout.width,
            height: Layout.height
        )
    }
}
