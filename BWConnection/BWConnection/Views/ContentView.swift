import SwiftUI

struct ContentView: View {
    @State private var selection: AppSection = .pair

    let session: AppSession

    private var bluetooth: BluetoothService { session.client.bluetooth }
    private var device: DeviceState { session.device }

    var body: some View {
        VStack(spacing: 0) {
            TitleBarView()
            Divider().overlay(Theme.border)

            HStack(spacing: 0) {
                SidebarView(
                    selection: $selection,
                    isConnected: bluetooth.isReady,
                    deviceName: device.name ?? "",
                    battery: device.battery.map(String.init),
                    version: version
                )

                switch selection {
                case .device:
                    ScrollView {
                        HStack(alignment: .top, spacing: Layout.cardGap) {
                            VStack(spacing: Layout.cardGap) {
                                DeviceCardView(
                                    name: device.name ?? "", codec: "AAC", profile: device.profile)
                                AmbientControlCard(state: device)
                                ToneControlCard(state: device)
                            }
                            .frame(maxWidth: .infinity, alignment: .top)

                            VStack(spacing: Layout.cardGap) {
                                PairedDevicesCard(state: device)
                                QuickActionCard(state: device)
                                    .zIndex(1)
                                SensorsCard(state: device)
                                ActionsCard(state: device)
                            }
                            .frame(maxWidth: .infinity, alignment: .top)
                        }
                        .padding(Layout.contentPadding)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.surfaceContent)
                case .diagnostics:
                    TransportTestView(client: session.client)
                default:
                    Text(sectionTitle)
                        .font(.rowTitle)
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.surfaceContent)
                }
            }
        }
        .task { session.device.start() }
        .task(id: bluetooth.state) {
            guard bluetooth.isReady, !device.hasLoaded else { return }
            await device.refresh()
        }
        .onChange(of: bluetooth.state) { _, state in
            if state != .ready { device.connectionLost() }
        }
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
