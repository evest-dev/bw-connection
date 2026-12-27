import SwiftUI

/// Audio del Mac: elegir la salida y ajustar el volumen.
struct AudioCard: View {
    let audio: AudioService

    @State private var isOpen = false
    @State private var draftVolume: Float?
    /// Alto del botón de salida, para colgar la lista justo debajo.
    @State private var controlHeight: CGFloat = 44

    private var current: AudioService.Output? {
        audio.outputs.first { $0.id == audio.defaultOutputID }
    }

    private var volume: Float { draftVolume ?? audio.volume }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            Text("AUDIO DEL MAC")
                .font(.sectionLabel)
                .tracking(Layout.sectionLabelTracking)
                .foregroundStyle(Theme.textSecondary)

            picker
            volumeRow

            if let error = audio.lastError {
                Text(error)
                    .font(.mono)
                    .foregroundStyle(Theme.textMuted)
            }
        }
        .padding(Layout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            // El borde va en el fondo: si no, cruzaría el desplegable.
            ZStack {
                RoundedRectangle(cornerRadius: Layout.cardRadius).fill(Theme.surfaceElevated)
                RoundedRectangle(cornerRadius: Layout.cardRadius)
                    .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
            }
        }
        .onAppear { audio.refresh() }
        .task {
            // Red de seguridad: si el aviso del sistema no llega, esto mantiene el
            // volumen al día mientras la tarjeta está visible.
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(500))
                audio.refreshVolume()
            }
        }
    }

    /// Mostrar la salida activa y, al pulsar, la lista de salidas.
    private var picker: some View {
        Button {
            isOpen.toggle()
            if isOpen { audio.refresh() }
        } label: {
            HStack(spacing: Layout.audioPickerGap) {
                Text(current?.name ?? "Sin salida")
                    .font(.paragraph)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)

                Spacer(minLength: 0)

                Image("chevron-right")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .rotationEffect(.degrees(isOpen ? -90 : 90))
                    .frame(width: Layout.audioChevronSize, height: Layout.audioChevronSize)
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.horizontal, Layout.audioPickerHPadding)
            .padding(.vertical, Layout.audioPickerVPadding)
            .background(Theme.inputBackground, in: RoundedRectangle(cornerRadius: Layout.audioPickerRadius))
            .contentShape(RoundedRectangle(cornerRadius: Layout.audioPickerRadius))
        }
        .buttonStyle(.plain)
        .background(
            GeometryReader { proxy in
                Color.clear
                    .onAppear { controlHeight = proxy.size.height }
                    .onChange(of: proxy.size.height) { _, height in controlHeight = height }
            }
        )
        .overlay(alignment: .topLeading) {
            if isOpen {
                VStack(spacing: 0) {
                    ForEach(audio.outputs) { output in
                        option(output)
                    }
                }
                .padding(.vertical, Layout.audioListGap)
                .background(Theme.inputBackground, in: RoundedRectangle(cornerRadius: Layout.audioPickerRadius))
                .overlay(
                    RoundedRectangle(cornerRadius: Layout.audioPickerRadius)
                        .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
                )
                .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
                .offset(y: controlHeight + Layout.audioListGap)
            }
        }
        .zIndex(1)
    }

    private func option(_ output: AudioService.Output) -> some View {
        Button {
            isOpen = false
            audio.select(output)
        } label: {
            HStack(spacing: Layout.audioOptionGap) {
                Text(output.name)
                    .font(.body)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)

                if output.isBluetooth {
                    Text("Bluetooth")
                        .font(.tag)
                        .foregroundStyle(Theme.textMuted)
                }

                Spacer(minLength: 0)

                if output.id == audio.defaultOutputID {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                }
            }
            .padding(.horizontal, Layout.audioPickerHPadding)
            .padding(.vertical, Layout.audioOptionVPadding)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Mostrar el volumen de la salida activa y permitir cambiarlo.
    private var volumeRow: some View {
        HStack(spacing: Layout.audioSliderSpacing) {
            Image(systemName: "speaker.wave.2")
                .font(.system(size: Layout.audioIconSize))
                .foregroundStyle(Theme.textSecondary)

            Slider(
                value: Binding(
                    get: { Double(volume) },
                    set: { value in
                        draftVolume = Float(value)
                        audio.setVolume(Float(value))
                    }
                ),
                in: 0...1,
                onEditingChanged: { editing in
                    audio.draftIgnore = editing
                    if !editing { draftVolume = nil }
                }
            )
            .tint(Theme.accent)

            Text("\(Int((volume * 100).rounded()))%")
                .font(.valueText)
                .foregroundStyle(Theme.textMuted)
                .frame(width: Layout.audioPercentWidth, alignment: .trailing)
        }
    }
}
