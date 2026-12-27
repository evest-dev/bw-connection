import SwiftUI

/// Opción de una lista del panel: icono opcional, texto y palomita si es la activa.
struct PanelOption: View {
    private let title: String
    private let icon: Image?
    private let active: Bool
    private let action: () -> Void

    init(_ title: String, icon: Image? = nil, active: Bool, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.active = active
        self.action = action
    }

    /// Opción con icono de recurso de la aplicación.
    init(_ title: String, asset: String, active: Bool, action: @escaping () -> Void) {
        self.init(
            title, icon: Image(asset).renderingMode(.template), active: active, action: action)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Layout.panelOptionSpacing) {
                if let icon {
                    icon
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: Layout.panelOptionIconSize, height: Layout.panelOptionIconSize
                        )
                        .foregroundStyle(active ? Theme.textPrimary : Theme.textSecondary)
                }

                Text(title)
                    .font(.panelOption)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if active {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            .padding(.horizontal, Layout.panelOptionHPadding)
            .padding(.vertical, Layout.panelOptionVPadding)
            .background(
                active ? Theme.panelControl : Color.clear,
                in: RoundedRectangle(cornerRadius: Layout.panelOptionRadius)
            )
            .contentShape(RoundedRectangle(cornerRadius: Layout.panelOptionRadius))
        }
        .buttonStyle(.plain)
    }
}
