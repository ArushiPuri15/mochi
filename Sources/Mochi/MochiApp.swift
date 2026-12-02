import SwiftUI
import AppKit

@main
struct MochiApp: App {
    @NSApplicationDelegateAdaptor(PetAppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}

final class PetAppDelegate: NSObject, NSApplicationDelegate {
    private var controller: PetPanelController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        controller = PetPanelController()
        controller?.show()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
}

@MainActor
final class PetPanelController: ObservableObject {
    private var panel: NSPanel?
    private var movementTimer: Timer?
    private let petDirection = PetDirection()
    private var currentX: CGFloat = 0
    private var direction: CGFloat = 1
    private let panelSize = NSSize(width: 190, height: 190)

    func show() {
        guard panel == nil, let screen = NSScreen.main else { return }
        let frame = screen.visibleFrame
        currentX = frame.minX + 30

        let petPanel = NSPanel(
            contentRect: NSRect(x: currentX, y: frame.minY + 4, width: panelSize.width, height: panelSize.height),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        petPanel.isOpaque = false
        petPanel.backgroundColor = .clear
        petPanel.hasShadow = false
        petPanel.level = .floating
        petPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        petPanel.isMovableByWindowBackground = false
        petPanel.hidesOnDeactivate = false
        petPanel.contentView = NSHostingView(
    rootView: PetView(direction: petDirection)
)
        petPanel.orderFrontRegardless()
        panel = petPanel

        movementTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.movePet() }
        }
    }

    private func movePet() {
    guard let panel, let screen = panel.screen ?? NSScreen.main else { return }

    let bounds = screen.visibleFrame
    let minX = bounds.minX + 8
    let maxX = bounds.maxX - panelSize.width - 8

    currentX += direction * 0.55

    if currentX >= maxX {
        currentX = maxX
        direction = -1
        petDirection.isFacingRight = true
    }

    if currentX <= minX {
        currentX = minX
        direction = 1
        petDirection.isFacingRight = false
    }

    panel.setFrameOrigin(NSPoint(x: currentX, y: bounds.minY + 2))
}

deinit {
    movementTimer?.invalidate()
}}
