import SwiftUI

/// Prueba temporal del transporte: arranca el enlace, se conecta y pide comandos.
struct TransportTestView: View {
    @State private var client = BWClient()
    @State private var reply = "—"

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Prueba del transporte")
                .font(.productTitle)
                .foregroundStyle(Theme.textPrimary)

            Text(stateTitle)
                .font(.rowDetail)
                .foregroundStyle(Theme.textSecondary)

            if !client.bluetooth.devices.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("DISPOSITIVOS")
                        .font(.sectionLabel)
                        .tracking(Layout.sectionLabelTracking)
                        .foregroundStyle(Theme.textSection)

                    ForEach(client.bluetooth.devices) { device in
                        Text("\(device.name)  \(device.rssi) dBm")
                            .font(.mono)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }

            HStack(spacing: 12) {
                Button("Leer batería (08:0C)") {
                    Task {
                        await read(BWRPCCommand(namespace: 0x08, commandID: 0x0C, name: "Batería"))
                    }
                }
                Button("Leer control ambiental (03:01)") {
                    Task {
                        await read(BWRPCCommand(namespace: 0x03, commandID: 0x01, name: "Control ambiental"))
                    }
                }
            }
            .disabled(!client.bluetooth.isReady)

            Text("Respuesta: \(reply)")
                .font(.mono)
                .foregroundStyle(Theme.textSecondary)

            Spacer()
        }
        .padding(Layout.contentPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.surfaceContent)
        .task { client.start() }
    }

    private var stateTitle: String {
        switch client.bluetooth.state {
        case .idle: "Sin iniciar"
        case .unauthorized: "Permiso de Bluetooth denegado"
        case .poweredOff: "Bluetooth apagado"
        case .scanning: "Buscando el auricular…"
        case .connecting: "Conectando…"
        case .discovering: "Descubriendo servicios…"
        case .ready: "Conectado"
        case .failed(let reason): "Fallo: \(reason)"
        }
    }

    private func read(_ command: BWRPCCommand) async {
        let message = await client.exchange(command)
        reply = message?.valueDescription ?? "sin respuesta"
    }
}
