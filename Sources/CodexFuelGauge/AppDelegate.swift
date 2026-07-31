import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let client = CodexBarClient()
    private var panelControllers: [GaugePanelController] = []
    private var refreshTimer: Timer?
    private var screenObserver: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        rebuildPanels()
        refreshUsage()

        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshUsage()
            }
        }
        refreshTimer?.tolerance = 10

        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.rebuildPanels()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        refreshTimer?.invalidate()
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
        }
    }

    private func rebuildPanels() {
        panelControllers.forEach { $0.close() }
        panelControllers = NSScreen.screens.map(GaugePanelController.init(screen:))
    }

    private func refreshUsage() {
        Task.detached(priority: .utility) { [client] in
            let snapshot: CodexUsageSnapshot
            do {
                snapshot = try client.fetchUsage()
            } catch {
                NSLog("Codex Fuel Gauge: %@", error.localizedDescription)
                snapshot = .unavailable
            }

            await MainActor.run { [weak self] in
                self?.panelControllers.forEach { $0.update(snapshot) }
            }
        }
    }
}
