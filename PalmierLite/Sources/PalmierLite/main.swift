import AppKit
import SwiftUI

let project = VideoProject()

class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let root = ContentView()
            .environmentObject(project)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 960, height: 580),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false)
        window.title = "Palmier Lite"
        window.center()
        window.setFrameAutosaveName("PalmierLiteMain")
        window.contentView = NSHostingView(rootView: root)
        window.minSize = NSSize(width: 860, height: 480)
        window.makeKeyAndOrderFront(nil)
        self.window = window

        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

NSApp.setActivationPolicy(.regular)
let delegate = AppDelegate()
NSApp.delegate = delegate
NSApp.run()
