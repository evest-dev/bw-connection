import SwiftUI

/// Tarjeta superior del auricular: transmisión, ilustración, firma y nombre.
struct DeviceCardView: View {
    let name: String
    let codec: String
    let profile: DeviceProfile

    var body: some View {
        VStack(spacing: 0) {
            badge

            Spacer(minLength: 12)

            illustration

            Spacer(minLength: 12)

            Text("BW CONNECTION")
                .font(.mono)
                .tracking(Layout.brandTracking)
                .foregroundStyle(Theme.textSubtitle)

            Text(name.isEmpty ? "Sin conexión" : name)
                .font(.productTitle)
                .foregroundStyle(Theme.textPrimary)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Layout.cardPadding)
        .padding(.horizontal, Layout.cardPadding)
        .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
        )
    }

    private var badge: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Theme.accent)
                .frame(width: Layout.badgeDotSize, height: Layout.badgeDotSize)

            Text("TRANSMISIÓN \(codec)")
                .font(.mono)
                .tracking(Layout.badgeTracking)
                .foregroundStyle(Theme.accent)
        }
        .padding(.horizontal, Layout.badgeHPadding)
        .padding(.vertical, Layout.badgeVPadding)
        .background(Theme.inputBackground, in: Capsule())
        .overlay(
            Capsule().strokeBorder(Theme.pillBorder, lineWidth: Layout.borderWidth)
        )
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var illustration: some View {
        if let asset = profile.illustration {
            Image(asset)
                .resizable()
                .scaledToFit()
                .frame(
                    width: Layout.deviceIllustrationWidth, height: Layout.deviceIllustrationHeight)
        } else {
            Image("headphones")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(height: Layout.deviceIllustrationFallback)
                .foregroundStyle(Theme.textMuted.opacity(0.5))
        }
    }
}
