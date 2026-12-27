import SwiftUI

@main
struct BWConnectionApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    /// La sesión vive lo que dura la app: cerrar la ventana no la destruye.
    @State private var session = AppSession()

    var body: some Scene {
        WindowGroup("BW Connection", id: "main") {
            ContentView(session: session)
                .task { delegate.session = session }
                .frame(minWidth: Layout.minWidth, minHeight: Layout.minHeight)
                .background(Theme.surface)
                .ignoresSafeArea(.container, edges: .top)
        }
        .defaultSize(width: Layout.minWidth, height: Layout.minHeight)
        .windowResizability(.contentMinSize)
        .windowStyle(.hiddenTitleBar)

        MenuBarExtra {
            StatusPanel(session: session, onQuit: { AppDelegate.shared?.quitForReal() })
        } label: {
            Image("headphones")
        }
        .menuBarExtraStyle(.window)
    }
}
