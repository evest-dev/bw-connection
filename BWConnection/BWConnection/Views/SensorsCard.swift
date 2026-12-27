import SwiftUI

/// Sensores y energía: espera automática, sensor de colocación y su sensibilidad.
struct SensorsCard: View {
    let state: DeviceState

    /// Borradores: la interfaz cambia al instante y se vuelve a lo que confirma el auricular al releer.
    @State private var standbyDraft: Bool?
    @State private var wearDraft: Bool?
    @State private var sensitivityDraft: Int?
    /// Último valor de espera distinto de cero, para devolverlo al reactivar.
    @State private var lastStandbyMinutes = 15

    private var standbyOn: Bool { standbyDraft ?? ((state.standbyMinutes ?? 0) > 0) }
    private var standbyKnown: Bool { standbyDraft != nil || state.standbyMinutes != nil }
    /// Sin lectura no hay nivel seleccionado.
    private var sensitivity: Int? { sensitivityDraft ?? state.wearSensitivity }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ToggleRow(
                symbol: "sensor-standby",
                title: "Modo de espera automático",
                detail: standbyOn
                    ? "Entra en modo de bajo consumo al cabo de \(state.standbyMinutes ?? 0) minutos"
                    : "Sin apagado automático",
                isOn: Binding(
                    get: { standbyOn },
                    set: { on in
                        standbyDraft = on
                        let minutes = on ? lastStandbyMinutes : 0
                        Task {
                            await state.setStandby(minutes: minutes)
                            try? await Task.sleep(for: .milliseconds(400))
                            if standbyDraft == on { standbyDraft = nil }
                        }
                    }
                ),
                enabled: standbyKnown
            )

            divider

            ToggleRow(
                symbol: "sensor-wear",
                title: "Sensor de colocación",
                detail: "Control de reproducción inteligente",
                isOn: Binding(
                    get: { wearDraft ?? state.wearSensor ?? false },
                    set: { on in
                        wearDraft = on
                        Task {
                            await state.setWearSensor(on)
                            try? await Task.sleep(for: .milliseconds(400))
                            if wearDraft == on { wearDraft = nil }
                        }
                    }
                ),
                enabled: wearDraft != nil || state.wearSensor != nil
            )

            sensitivityPicker
        }
        .padding(.vertical, Layout.sensorCardVPadding)
        .onChange(of: state.standbyMinutes) { _, minutes in
            if let minutes, minutes > 0 { lastStandbyMinutes = minutes }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
        )
    }

    private var sensitivityPicker: some View {
        VStack(alignment: .leading, spacing: Layout.sensorSectionTop) {
            HStack(spacing: Layout.sensitivityGap) {
                ForEach(1...3, id: \.self) { level in
                    levelButton(level)
                }
            }
            .frame(maxWidth: .infinity)

            Text(
                "Si el sonido se interrumpe inesperadamente con los auriculares puestos, elige BAJO. Si no se interrumpe al levantar un casco, elige ALTO."
            )
            .font(.paragraph)
            .foregroundStyle(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Layout.sensorRowHPadding)
        .padding(.top, Layout.sensorSectionTop)
    }

    private func levelButton(_ level: Int) -> some View {
        let isActive = sensitivity == level
        let title = ["BAJO", "NORMAL", "ALTO"][level - 1]

        return Button {
            sensitivityDraft = level
            Task {
                await state.setWearSensitivity(level)
                try? await Task.sleep(for: .milliseconds(400))
                if sensitivityDraft == level { sensitivityDraft = nil }
            }
        } label: {
            VStack(spacing: Layout.sensitivityLabelGap) {
                ZStack {
                    Circle()
                        .fill(isActive ? Theme.accentSensitivityCircle : Theme.sensitivityInactive)
                        .frame(
                            width: Layout.sensitivityCircleSize,
                            height: Layout.sensitivityCircleSize)

                    HStack(spacing: Layout.sensitivityDotGap) {
                        Circle()
                            .fill(indicatorColor(isActive, active: false))
                            .frame(
                                width: Layout.sensitivityDotSize,
                                height: Layout.sensitivityDotSize)

                        indicatorShape(for: level, isActive: isActive)

                        Circle()
                            .fill(indicatorColor(isActive, active: false))
                            .frame(
                                width: Layout.sensitivityDotSize,
                                height: Layout.sensitivityDotSize)
                    }
                }

                Text(title)
                    .font(.levelLabel)
                    .tracking(Layout.levelTracking)
                    .foregroundStyle(isActive ? Theme.textPrimary : Theme.textMuted)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func indicatorShape(for level: Int, isActive: Bool) -> some View {
        let color = indicatorColor(isActive, active: true)

        switch level {
        case 1:
            Capsule().fill(color).frame(width: 14, height: 5)
        case 2:
            Circle().fill(color).frame(width: 5, height: 5)
        default:
            Capsule().fill(color).frame(width: 2, height: 8)
        }
    }

    private func indicatorColor(_ isActive: Bool, active: Bool) -> Color {
        if isActive { return active ? Theme.textPrimary : Theme.textPrimary.opacity(0.65) }
        return active ? Theme.textSection : Theme.textMuted
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.border)
            .frame(height: Layout.borderWidth)
            .padding(.horizontal, Layout.sensorDividerHPadding)
    }
}

/// Fila con icono, título, detalle e interruptor.
private struct ToggleRow: View {
    let symbol: String
    let title: String
    let detail: String
    @Binding var isOn: Bool
    var enabled: Bool = true

    var body: some View {
        HStack(spacing: 12) {
            Image(symbol)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: Layout.sensorIconSize, height: Layout.sensorIconSize)
                .foregroundStyle(Theme.textSecondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.rowTitle)
                    .foregroundStyle(Theme.textPrimary)

                Text(detail)
                    .font(.rowDetail)
                    .foregroundStyle(Theme.textSection)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Toggle("", isOn: $isOn)
                .toggleStyle(.switch)
                .labelsHidden()
                .tint(Theme.accent)
                .disabled(!enabled)
        }
        .padding(.horizontal, Layout.sensorRowHPadding)
        .padding(.vertical, Layout.sensorRowVPadding)
    }
}
