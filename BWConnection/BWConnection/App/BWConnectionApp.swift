import SwiftUI

@main
struct BWConnectionApp: App {
    /// La sesión vive lo que dura la app: cerrar la ventana no la destruye.
    @State private var session = AppSession()

    var body: some Scene {
        WindowGroup("BW Connection", id: "main") {
            ContentView(session: session)
                .frame(minWidth: Layout.minWidth, minHeight: Layout.minHeight)
                .background(Theme.surface)
                .ignoresSafeArea(.container, edges: .top)
        }
        .defaultSize(width: Layout.minWidth, height: Layout.minHeight)
        .windowResizability(.contentMinSize)
        .windowStyle(.hiddenTitleBar)
    }
}
