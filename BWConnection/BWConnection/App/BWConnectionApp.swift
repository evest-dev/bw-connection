import SwiftUI

@main
struct BWConnectionApp: App {
    var body: some Scene {
        WindowGroup("BW Connection", id: "main") {
            ContentView()
                .frame(minWidth: Layout.minWidth, minHeight: Layout.minHeight)
                .background(Theme.surface)
                .ignoresSafeArea(.container, edges: .top)
        }
        .defaultSize(width: Layout.minWidth, height: Layout.minHeight)
        .windowResizability(.contentMinSize)
        .windowStyle(.hiddenTitleBar)
    }
}
