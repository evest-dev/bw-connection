import SwiftUI

/// Icono en círculo con el color de acento, para las filas del panel.
struct PanelBadge: View {
    private let icon: Image

    init(icon: Image) {
        self.icon = icon
    }

    init(asset: String) {
        self.init(icon: Image(asset).renderingMode(.template))
    }

    init(symbol: String) {
        self.init(icon: Image(systemName: symbol))
    }

    var body: some View {
        icon
            .resizable()
            .scaledToFit()
            .frame(width: Layout.panelBadgeIconSize, height: Layout.panelBadgeIconSize)
            .foregroundStyle(Theme.textPrimary)
            .frame(width: Layout.panelBadgeSize, height: Layout.panelBadgeSize)
            .background(Theme.panelControl, in: Circle())
    }
}
