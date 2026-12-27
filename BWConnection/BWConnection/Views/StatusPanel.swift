import AppKit
import SwiftUI

/// Panel del icono de la barra de menús.
struct StatusPanel: View {
    let session: AppSession
    /// Acción del botón «Salir»: la app la conecta con el cierre real.
    let onQuit: () -> Void

    @Environment(\.openWindow) private var openWindow

    private enum Route: Equatable {
        case main
        case ambient
        case output
    }

    @State private var route: Route = .main

    private var device: DeviceState { session.device }
    private var audio: AudioService { session.audio }
    /// El Mac tiene algún auricular Bluetooth como salida de audio.
    private var audioLinked: Bool {
        audio.outputs.contains(where: \.isBluetooth)
    }

    /// Enlace listo, auricular como salida de audio del Mac y datos cargados
    private var isReady: Bool {
        session.client.bluetooth.isReady && audioLinked && device.hasLoaded
    }

    var body: some View {
        Group {
            switch route {
            case .main:
                main
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .leading).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)))
            case .ambient:
                ambientDetail
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)))
            case .output:
                outputDetail
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)))
            }
        }
        .padding(Layout.panelPadding)
        // Ancho mínimo, no fijo: el panel mide lo que mida su contenido.
        .frame(minWidth: Layout.panelWidth, alignment: .topLeading)
        // El cristal va detrás y no manda en el alto, que lo pone el contenido.
        .background(PanelGlassBackground())
        .onAppear { audio.refresh() }
    }

    /// Cambiar de vista con la animación de ida o de vuelta.
    private func navigate(to newRoute: Route) {
        guard route != newRoute else { return }
        withAnimation(.easeInOut(duration: 0.2)) { route = newRoute }
    }

    /// Primera letra en mayúscula, el resto tal cual.
    private static func sentence(_ text: String) -> String {
        guard let first = text.first else { return text }
        return first.uppercased() + text.dropFirst()
    }

    // MARK: - Vista principal

    /// Cabecera, control ambiental, audio del Mac y pie.
    private var main: some View {
        VStack(alignment: .leading, spacing: Layout.panelSpacing) {
            header

            if isReady {
                PanelCard {
                    Button {
                        navigate(to: .ambient)
                    } label: {
                        PanelRow(
                            asset: device.ambientMode?.symbol ?? "anc-off",
                            title: "Control ambiental",
                            subtitle: device.ambientMode.map { Self.sentence($0.title) }
                                ?? "Elige un modo")
                    }
                    .buttonStyle(.plain)
                }

                PanelCard {
                    Button {
                        navigate(to: .output)
                    } label: {
                        PanelRow(
                            symbol: "speaker.wave.2.fill",
                            title: "Salida de audio",
                            subtitle: currentOutput?.name ?? "Sin salida")
                    }
                    .buttonStyle(.plain)
                }
            }

            footer
        }
    }

    /// Icono, nombre y estado de la batería.
    private var header: some View {
        HStack(spacing: Layout.panelRowSpacing) {
            PanelBadge(asset: "headphones")

            VStack(alignment: .leading, spacing: Layout.panelRowTextSpacing) {
                Text(title)
                    .font(.panelTitle)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)

                Text(detail)
                    .font(.panelDetail)
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
        .padding(.top, 2)
    }

    /// Salida de audio activa del Mac.
    private var currentOutput: AudioService.Output? {
        audio.outputs.first { $0.id == audio.defaultOutputID }
    }

    /// Nombre del auricular o el estado mientras no hay datos.
    private var title: String {
        guard isReady else { return audioLinked ? "Auricular" : "Sin auricular" }
        return device.name ?? "Auricular"
    }

    /// Frase del estado del auricular.
    private var detail: String {
        guard isReady else { return audioLinked ? "Conectando…" : "Esperando la conexión" }
        if let battery = device.battery {
            return device.isCharging == true
                ? "Batería \(battery) % · cargando" : "Batería \(battery) %"
        }
        return "Conectado"
    }

    // MARK: - Detalle: control ambiental

    /// Los tres modos de control ambiental, para cambiar sin abrir la ventana.
    private var ambientDetail: some View {
        VStack(alignment: .leading, spacing: Layout.panelDetailSpacing) {
            detailHeader("Control ambiental")

            PanelCard {
                VStack(spacing: Layout.panelRowTextSpacing) {
                    ForEach(ANCMode.displayOrder) { mode in
                        modeOption(mode)
                    }
                }
            }
        }
    }

    /// Una opción de modo: icono, nombre y palomita si es el activo.
    private func modeOption(_ mode: ANCMode) -> some View {
        PanelOption(
            Self.sentence(mode.title),
            asset: mode.symbol,
            active: device.ambientMode == mode
        ) {
            Task { await device.setAmbient(mode) }
            navigate(to: .main)
        }
    }

    // MARK: - Detalle: salida de audio

    /// Salidas de audio del Mac, para cambiar la activa sin abrir la ventana.
    private var outputDetail: some View {
        VStack(alignment: .leading, spacing: Layout.panelDetailSpacing) {
            detailHeader("Salida de audio")

            PanelCard {
                VStack(spacing: Layout.panelRowTextSpacing) {
                    ForEach(audio.outputs) { output in
                        outputOption(output)
                    }
                }
            }
        }
    }

    /// Una salida de audio: nombre y palomita si es la activa.
    private func outputOption(_ output: AudioService.Output) -> some View {
        PanelOption(output.name, active: output.id == audio.defaultOutputID) {
            audio.select(output)
            navigate(to: .main)
        }
    }

    /// Cabecera de un detalle, con la vuelta a la vista principal.
    private func detailHeader(_ title: String) -> some View {
        HStack(spacing: Layout.panelDetailHeaderSpacing) {
            Button {
                navigate(to: .main)
            } label: {
                Image("chevron-right")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .rotationEffect(.degrees(180))
                    .frame(
                        width: Layout.panelBackChevronSize, height: Layout.panelBackChevronSize
                    )
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: Layout.panelBackSize, height: Layout.panelBackSize)
                    .background(Theme.panelControl, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)

            Text(title)
                .font(.panelDetailTitle)
                .foregroundStyle(Theme.textPrimary)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 2)
        .padding(.top, 2)
    }

    // MARK: - Pie

    /// Abrir la ventana principal o salir de la aplicación.
    private var footer: some View {
        HStack(spacing: Layout.panelFooterSpacing) {
            Button {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            } label: {
                Text("Abrir ventana")
                    .font(.panelButton)
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Layout.panelFooterVPadding)
                    .background(Theme.panelControl, in: Capsule())
            }
            .buttonStyle(.plain)

            Button(action: onQuit) {
                Text("Salir")
                    .font(.panelButton)
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, Layout.panelFooterHPadding)
                    .padding(.vertical, Layout.panelFooterVPadding)
                    .background(Theme.panelControl, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}
