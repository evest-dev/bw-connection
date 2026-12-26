import SwiftUI

/// Listado de dispositivos emparejados: solo lectura. El activo primero y como mucho dos.
struct PairedDevicesCard: View {
    let state: DeviceState

    /// El auricular entrega la lista por orden de uso; se muestra el activo y el
    /// anterior, el que sigue en la lista.
    private var devices: [PairedDevice] {
        let sorted = state.pairedDevices.sorted { lhs, rhs in
            lhs.active && !rhs.active
        }
        return Array(sorted.prefix(2))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            HStack(spacing: 8) {
                Text("DISPOSITIVOS EMPAREJADOS")
                    .font(.sectionLabel)
                    .tracking(Layout.sectionLabelTracking)
                    .foregroundStyle(Theme.textSecondary)

                Spacer(minLength: 0)

                Image("chevron-right")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Layout.pairedChevronSize, height: Layout.pairedChevronSize)
                    .foregroundStyle(Theme.textSecondary)
            }

            if devices.isEmpty {
                Text(state.hasLoaded ? "Ninguno." : "Buscando…")
                    .font(.body)
                    .foregroundStyle(Theme.textMuted)
            } else {
                HStack(spacing: Layout.pairedGap) {
                    ForEach(devices) { device in
                        item(for: device)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(Layout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
        )
    }

    private func item(for device: PairedDevice) -> some View {
        HStack(spacing: Layout.pairedSpacing) {
            if device.active {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: Layout.pairedCheckSize, height: Layout.pairedCheckSize)
                    .background(Theme.checkBackground, in: Circle())
            } else {
                Circle()
                    .strokeBorder(Theme.textSection.opacity(0.6), lineWidth: Layout.borderWidth)
                    .frame(width: Layout.pairedInactiveCircle, height: Layout.pairedInactiveCircle)
            }

            Text(device.name)
                .font(.pairedLabel)
                .foregroundStyle(device.active ? Theme.textPrimary : Theme.textSecondary)
                .lineLimit(1)
                .frame(maxWidth: Layout.pairedNameMaxWidth, alignment: .leading)
        }
        .padding(.horizontal, Layout.pairedHPadding)
        .padding(.vertical, Layout.pairedVPadding)
        .background(device.active ? Color.clear : Theme.inputBackground, in: RoundedRectangle(cornerRadius: Layout.pairedRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Layout.pairedRadius)
                .strokeBorder(device.active ? Theme.textPrimary : Theme.pillBorder, lineWidth: Layout.borderWidth)
        )
    }
}
