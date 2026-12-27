import AppKit
import SwiftUI

/// Tarjeta de conexión: confirma el estado si está conectado o dice qué falta.
struct DevicePickerCard: View {
    let bluetooth: BluetoothService
    let audio: AudioService
    let deviceName: String
    let battery: String?
    let onOpenDevice: () -> Void

    /// Confirmar la ausencia de salida de audio tras un margen: al reconectar
    /// desaparece un instante y no debe parecer que está desemparejado.
    @State private var audioAbsent = false

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            Text("AURICULAR")
                .font(.sectionLabel)
                .tracking(Layout.sectionLabelTracking)
                .foregroundStyle(Theme.textSecondary)

            if isConnected {
                connected
            } else {
                disconnected
            }
        }
        .padding(Layout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
        )
        .onAppear { audio.refresh() }
        .task(id: audioConnected) {
            if audioConnected {
                audioAbsent = false
                return
            }
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            audioAbsent = true
        }
    }

    /// Confirmar el estado cuando el auricular está conectado y ofrecer volver a él.
    private var connected: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            HStack(spacing: Layout.pickerRowGap) {
                Circle()
                    .fill(Theme.accent)
                    .frame(width: Layout.pickerDotSize, height: Layout.pickerDotSize)

                Text(deviceName.isEmpty ? "Auricular" : deviceName)
                    .font(.pairedLabel)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if let battery {
                    Text("Batería \(battery) %")
                        .font(.valueText)
                        .foregroundStyle(Theme.textSection)
                }
            }

            Text("El auricular está emparejado y conectado a este Mac.")
                .font(.paragraph)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: Layout.pickerButtonGap) {
                pickerButton("Ir al auricular") { onOpenDevice() }
                pickerButton("Ajustes de Bluetooth") { openBluetoothSettings() }
            }
        }
    }

    /// Mostrar el progreso, el mensaje del estado y el botón de emparejar si falta.
    private var disconnected: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            HStack(spacing: Layout.pickerMessageGap) {
                if bluetooth.state != .ready || !audioConnected {
                    ProgressView()
                        .controlSize(.small)
                        .tint(Theme.accent)
                }

                Text(message)
                    .font(.paragraph)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if audioAbsent {
                pickerButton("Emparejar en Bluetooth") { openBluetoothSettings() }
            }
        }
    }

    private func pickerButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.buttonLabel)
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, Layout.pickerButtonHPadding)
                .padding(.vertical, Layout.pickerButtonVPadding)
                .background(Theme.inputBackground, in: RoundedRectangle(cornerRadius: Layout.pickerButtonRadius))
        }
        .buttonStyle(.plain)
    }

    private func openBluetoothSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.BluetoothSettings")
        else { return }
        NSWorkspace.shared.open(url)
    }

    /// El Mac tiene algún auricular Bluetooth como salida de audio.
    private var audioConnected: Bool {
        audio.outputs.contains { $0.isBluetooth }
    }

    private var isConnected: Bool {
        bluetooth.state == .ready && audioConnected
    }

    /// Decir qué está pasando según el estado del enlace y del audio.
    private var message: String {
        if !audioConnected {
            return audioAbsent
                ? "El auricular no está emparejado en este Mac. Empareja el dispositivo por Bluetooth y aparecerá aquí."
                : "Conectando con el auricular…"
        }

        switch bluetooth.state {
        case .ready:
            return ""
        case .connecting, .discovering:
            return "Dispositivo encontrado. Conectando…"
        case .scanning:
            return audioConnected
                ? "El Mac ya tiene el auricular. Conectando el canal de control…"
                : "Buscando el auricular…"
        case .failed:
            return "No se encontró el auricular. Enciéndelo y vuelve a buscar."
        case .unauthorized:
            return "Falta el permiso de Bluetooth. Actívalo en Ajustes del Sistema."
        case .poweredOff:
            return "El Bluetooth está apagado."
        case .idle:
            return "Sin conexión. Volviendo a buscar…"
        }
    }
}
