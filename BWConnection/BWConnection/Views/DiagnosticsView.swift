import SwiftUI

/// Pantalla de diagnóstico: conectar, leer todos los comandos y ver el registro en vivo.
struct DiagnosticsView: View {
    let diagnostics: DiagnosticsState

    var body: some View {
        VStack(spacing: 0) {
            statusBar
            Divider().overlay(Theme.border)
            content
        }
        .background(Theme.surfaceContent)
    }

    /// Nombre del auricular y estado del enlace.
    private var statusBar: some View {
        HStack(spacing: Layout.diagnosticsStatusSpacing) {
            Text(diagnostics.deviceName.isEmpty ? "Sin conexión" : diagnostics.deviceName)
                .font(.navMain)
                .foregroundStyle(Theme.textPrimary)

            Spacer()

            Text(stateTitle)
                .font(.valueText)
                .foregroundStyle(Theme.textMuted)
        }
        .padding(.horizontal, Layout.cardPadding)
        .padding(.vertical, Layout.diagnosticsStatusVPadding)
        .background(Theme.surface)
    }

    /// Estado del enlace en palabras.
    private var stateTitle: String {
        switch diagnostics.bluetooth.state {
        case .idle: "Sin iniciar"
        case .unauthorized: "Permiso de Bluetooth denegado"
        case .poweredOff: "Bluetooth apagado"
        case .scanning: "Buscando dispositivos"
        case .connecting: "Conectando"
        case .discovering: "Descubriendo servicios"
        case .ready: "Conectado"
        case .failed(let reason): reason
        }
    }

    /// Lo que se ve según el estado del enlace.
    @ViewBuilder
    private var content: some View {
        switch diagnostics.bluetooth.state {
        case .ready:
            HStack(alignment: .top, spacing: 0) {
                readingsPane
                Divider().overlay(Theme.border)
                eventsPane
            }
        case .scanning, .idle, .connecting, .discovering:
            devicePane
        case .unauthorized, .poweredOff, .failed:
            messagePane
        }
    }

    // MARK: - Dispositivos

    /// Lista de auriculares encontrados, para conectar a mano.
    private var devicePane: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            sectionTitle("Dispositivos encontrados")

            if !diagnostics.bluetooth.serviceUUIDs.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    sectionTitle("Servicios del dispositivo")
                    ForEach(diagnostics.bluetooth.serviceUUIDs, id: \.self) { uuid in
                        Text(uuid)
                            .font(.mono)
                            .foregroundStyle(Theme.textSecondary)
                            .textSelection(.enabled)
                    }
                }
                .padding(.bottom, Layout.audioOptionVPadding)
            }

            if diagnostics.bluetooth.devices.isEmpty {
                Text("Ninguno todavía. Enciende el auricular y espera.")
                    .font(.paragraph)
                    .foregroundStyle(Theme.textMuted)
            } else {
                ScrollView {
                    VStack(spacing: Layout.diagnosticsListGap) {
                        ForEach(diagnostics.bluetooth.devices) { device in
                            Button {
                                diagnostics.bluetooth.connect(device)
                            } label: {
                                HStack {
                                    Text(device.name)
                                        .font(.pairedLabel)
                                        .foregroundStyle(Theme.textPrimary)
                                    Spacer()
                                    Text("\(device.rssi) dBm")
                                        .font(.valueText)
                                        .foregroundStyle(Theme.textMuted)
                                }
                                .padding(.horizontal, Layout.diagnosticsDeviceHPadding)
                                .padding(.vertical, Layout.diagnosticsDeviceVPadding)
                                .background(
                                    Theme.surfaceElevated,
                                    in: RoundedRectangle(
                                        cornerRadius: Layout.diagnosticsDeviceRadius)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            Spacer()
        }
        .padding(Layout.contentPadding)
    }

    // MARK: - Lecturas

    /// Tabla de comandos leídos y botones para releer y probar la escritura.
    private var readingsPane: some View {
        VStack(alignment: .leading, spacing: Layout.diagnosticsPaneSpacing) {
            HStack(spacing: Layout.diagnosticsPaneSpacing) {
                Button(
                    diagnostics.isProbing
                        ? "Leyendo…" : "Leer los \(BWRPCCatalog.all.count) comandos"
                ) {
                    Task { await diagnostics.probeAll(force: true) }
                }
                .disabled(diagnostics.isProbing)

                Text("EQ: \(diagnostics.equalizerBands.map { "\($0) bandas" } ?? "—")")
                    .font(.valueText)
                    .foregroundStyle(Theme.textMuted)

                Spacer()
            }

            ScrollView {
                VStack(spacing: 0) {
                    ForEach(diagnostics.rows) { row in
                        HStack(
                            alignment: .firstTextBaseline,
                            spacing: Layout.diagnosticsColumnSpacing
                        ) {
                            Text(row.command.key)
                                .font(.valueText)
                                .foregroundStyle(Theme.textMuted)
                                .frame(width: Layout.diagnosticsKeyWidth, alignment: .leading)
                            Text(row.command.name)
                                .font(.rowDetail)
                                .foregroundStyle(Theme.textSecondary)
                                .frame(width: Layout.diagnosticsNameWidth, alignment: .leading)
                            Text(row.text)
                                .font(.valueText)
                                .foregroundStyle(row.failed ? Theme.textMuted : Theme.accent)
                                .lineLimit(1)
                            Spacer()
                        }
                        .padding(.horizontal, Layout.diagnosticsRowHPadding)
                        .padding(.vertical, Layout.diagnosticsRowVPadding)
                        .background(
                            RoundedRectangle(cornerRadius: Layout.diagnosticsRowRadius)
                                .fill(row.isFresh ? Theme.accent.opacity(0.12) : .clear)
                        )
                    }
                }
            }
        }
        .padding(Layout.cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Registro

    /// Tramas que llegan en vivo y lista de emparejados.
    private var eventsPane: some View {
        VStack(alignment: .leading, spacing: Layout.diagnosticsPaneSpacing) {
            HStack(spacing: Layout.diagnosticsStatusSpacing) {
                sectionTitle("En vivo")
                Spacer()
                Text("\(diagnostics.events.count)")
                    .font(.valueText)
                    .foregroundStyle(Theme.textMuted)
            }

            if !diagnostics.pairedDevices.isEmpty {
                VStack(alignment: .leading, spacing: Layout.diagnosticsEventSpacing) {
                    sectionTitle("Emparejados")
                    ForEach(diagnostics.pairedDevices) { device in
                        HStack(spacing: Layout.diagnosticsEventSpacing) {
                            Text(device.name)
                                .font(.valueText)
                                .foregroundStyle(
                                    device.active ? Theme.accent : Theme.textSecondary)
                            if device.active {
                                Text("activo")
                                    .font(.mono)
                                    .foregroundStyle(Theme.accent)
                            }
                            Spacer()
                        }
                    }
                }
                .padding(.bottom, Layout.audioOptionVPadding)
            }

            if diagnostics.events.isEmpty {
                Text("Pulsa un botón del auricular y aparecerá aquí.")
                    .font(.pageText)
                    .foregroundStyle(Theme.textMuted)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: Layout.diagnosticsEventSpacing) {
                            ForEach(diagnostics.events) { event in
                                HStack(spacing: Layout.diagnosticsEventSpacing) {
                                    Text(event.time, format: .dateTime.hour().minute().second())
                                        .font(.mono)
                                        .foregroundStyle(Theme.textMuted)
                                    Text(event.key)
                                        .font(.mono)
                                        .foregroundStyle(Theme.textMuted)
                                    Text(event.name)
                                        .font(.rowDetail)
                                        .foregroundStyle(Theme.textSecondary)
                                    Text(event.text)
                                        .font(.valueText)
                                        .foregroundStyle(
                                            event.isNotification
                                                ? Theme.accent : Theme.textPrimary)
                                    Spacer()
                                }
                                .id(event.id)
                            }
                        }
                    }
                    .onChange(of: diagnostics.events.count) {
                        if let last = diagnostics.events.last {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }
        }
        .padding(Layout.cardPadding)
        .frame(width: Layout.diagnosticsEventsWidth)
        .frame(maxHeight: .infinity)
    }

    /// Aviso cuando el enlace no puede usarse.
    private var messagePane: some View {
        VStack(spacing: Layout.diagnosticsPaneSpacing) {
            Text(stateTitle)
                .font(.rowTitle)
                .foregroundStyle(Theme.textPrimary)
            Text("Revisa los permisos de Bluetooth en Ajustes del Sistema.")
                .font(.pageText)
                .foregroundStyle(Theme.textMuted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Rótulo de sección dentro de la pantalla.
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.sectionLabel)
            .tracking(Layout.sectionLabelTracking)
            .foregroundStyle(Theme.textSection)
    }
}
