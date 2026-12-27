import SwiftUI

/// Tarjeta del panel de la barra, sobre el fondo translúcido.
struct PanelCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(Layout.panelCardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Theme.panelCard, in: RoundedRectangle(cornerRadius: Layout.panelCardRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Layout.panelCardRadius)
                    .strokeBorder(Theme.panelBorder, lineWidth: Layout.borderWidth)
            )
    }
}
