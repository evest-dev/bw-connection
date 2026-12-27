import SwiftUI

struct ContentView: View {
    @State private var selection: AppSection = .pair

    let session: AppSession

    private var bluetooth: BluetoothService { session.client.bluetooth }
    private var device: DeviceState { session.device }
    private var audio: AudioService { session.audio }

    /// Comprobar que el canal BLE está listo y que el auricular es salida de audio del Mac.
    private var isConnected: Bool {
        bluetooth.isReady && audio.outputs.contains(where: \.isBluetooth)
    }

    var body: some View {
        VStack(spacing: 0) {
            TitleBarView()
            Divider().overlay(Theme.border)

            HStack(spacing: 0) {
                SidebarView(
                    selection: $selection,
                    isConnected: isConnected,
                    deviceName: device.name ?? "",
                    battery: device.battery.map(String.init),
                    version: version
                )

                switch selection {
                case .pair:
                    VStack {
                        DevicePickerCard(
                            bluetooth: bluetooth,
                            audio: audio,
                            deviceName: device.name ?? "",
                            battery: device.battery.map(String.init),
                            onOpenDevice: { selection = .device }
                        )
                        Spacer()
                    }
                    .padding(Layout.contentPadding)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .background(Theme.surfaceContent)
                case .device:
                    if device.hasLoaded {
                        cards
                    } else {
                        DeviceSkeletonView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Theme.surfaceContent)
                    }
                case .help:
                    HelpView(profile: device.profile, isConnected: isConnected)
                case .legal:
                    LegalView()
                case .version:
                    VersionView(version: version)
                case .diagnostics:
                    DiagnosticsView(diagnostics: session.diagnostics)
                default:
                    Text(sectionTitle)
                        .font(.rowTitle)
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.surfaceContent)
                }
            }
        }
        .task {
            session.device.start()
            // Pasar al enlace si el Mac ya tiene una salida de audio Bluetooth.
            bluetooth.audioRoutePresent = audio.outputs.contains(where: \.isBluetooth)
        }
        .onChange(of: audio.outputs) { _, outputs in
            bluetooth.audioRoutePresent = outputs.contains(where: \.isBluetooth)
        }
        .onChange(of: isConnected) { _, connected in
            // Al conectar, entrar en el auricular; al perderlo, volver a Emparejar.
            if connected {
                selection = .device
            } else if selection == .device {
                selection = .pair
            }
        }
        .task(id: bluetooth.state) {
            guard bluetooth.isReady, !device.hasLoaded else { return }
            await device.refresh()
        }
        .onChange(of: bluetooth.state) { _, state in
            if state != .ready { device.connectionLost() }
        }
    }

    private var cards: some View {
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
