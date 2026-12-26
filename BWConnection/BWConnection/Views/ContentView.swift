import SwiftUI

struct ContentView: View {
    @State private var selection: AppSection = .pair

    let session: AppSession

    var body: some View {
        VStack(spacing: 0) {
            TitleBarView()
            Divider().overlay(Theme.border)

            HStack(spacing: 0) {
                SidebarView(
                    selection: $selection,
                    isConnected: false,
                    deviceName: "",
                    battery: nil,
                    version: version
                )

                if selection == .diagnostics {
                    TransportTestView(client: session.client)
                } else {
                    Text(sectionTitle)
                        .font(.rowTitle)
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.surfaceContent)
                }
            }
        }
        .task { session.device.start() }
    }

    private var sectionTitle: String {
        switch selection {
        case .device: "Auricular"
        case .pair: "Emparejar"
        case .help: "Ayuda"
        case .legal: "Legal"
        case .version: "Versión"
        case .diagnostics: "Diagnóstico"
        }
    }

    private var version: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "0"
        return "\(short) (\(build))"
    }
}
