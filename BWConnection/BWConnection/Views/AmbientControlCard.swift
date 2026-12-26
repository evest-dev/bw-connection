import SwiftUI

/// Tarjeta de control ambiental: tres modos con su descripción.
struct AmbientControlCard: View {
    let state: DeviceState

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            Text("CONTROL AMBIENTAL")
                .font(.sectionLabel)
                .tracking(Layout.sectionLabelTracking)
                .foregroundStyle(Theme.textSecondary)

            HStack(spacing: Layout.controlOptionGap) {
                ForEach(ANCMode.displayOrder) { mode in
                    button(for: mode)
                }
            }
            .frame(maxWidth: .infinity)

            Text(state.ambientMode?.detail ?? "Elige un modo para el control ambiental.")
                .font(.body)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Layout.cardPadding)
        .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
        )
    }

    private func button(for mode: ANCMode) -> some View {
        let isActive = state.ambientMode == mode

        return Button {
            Task { await state.setAmbient(mode) }
        } label: {
            VStack(spacing: Layout.controlLabelGap) {
                ZStack {
                    Circle()
                        .fill(isActive ? Theme.accentNoiseCircle : Theme.controlInactive)
                        .frame(width: Layout.controlCircleSize, height: Layout.controlCircleSize)

                    Image(mode.symbol)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: Layout.controlIconSize, height: Layout.controlIconSize)
                        .foregroundStyle(isActive ? Theme.textPrimary : Theme.textSection)
                }

                Text(mode.shortTitle)
                    .font(.controlLabel)
                    .tracking(Layout.controlTracking)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(isActive ? Theme.textPrimary : Theme.textMuted)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
