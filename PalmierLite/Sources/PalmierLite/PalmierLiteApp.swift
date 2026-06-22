import SwiftUI

@main
struct PalmierLiteApp: App {
    var body: some Scene {
        WindowGroup("Palmier Lite") {
            ContentView()
                .frame(minWidth: 900, minHeight: 540)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: false))
    }
}
