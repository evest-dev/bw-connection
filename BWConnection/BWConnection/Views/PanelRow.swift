import SwiftUI

/// Fila pulsable del panel: icono, título, subtítulo y chevrón.
struct PanelRow: View {
    private let badge: PanelBadge
    private let title: String
    private let subtitle: String

    init(icon: Image, title: String, subtitle: String) {
        self.badge = PanelBadge(icon: icon)
        self.title = title
        self.subtitle = subtitle
    }

    init(asset: String, title: String, subtitle: String) {
        self.badge = PanelBadge(asset: asset)
        self.title = title
        self.subtitle = subtitle
    }

    init(symbol: String, title: String, subtitle: String) {
        self.badge = PanelBadge(symbol: symbol)
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        HStack(spacing: Layout.panelRowSpacing) {
            badge

            VStack(alignment: .leading, spacing: Layout.panelRowTextSpacing) {
                Text(title)
                    .font(.panelRowTitle)
                    .foregroundStyle(Theme.textPrimary)

                Text(subtitle)
                    .font(.panelDetail)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            Image("chevron-right")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: Layout.panelChevronSize, height: Layout.panelChevronSize)
                .foregroundStyle(Theme.textMuted)
        }
        .contentShape(Rectangle())
    }
}
