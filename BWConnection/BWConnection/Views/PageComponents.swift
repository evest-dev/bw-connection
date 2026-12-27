import SwiftUI

/// Rótulo de grupo de una página (mayúsculas) con su contenido debajo.
struct PageGroup<Content: View>: View {
    private let title: String
    private let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.pageGroupSpacing) {
            Text(title)
                .font(.sectionLabel)
                .tracking(Layout.sectionLabelTracking)
                .foregroundStyle(Theme.textSection.opacity(0.65))

            content
        }
    }
}

/// Tarjeta con borde y esquinas redondeadas para las filas de una página.
struct PageCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.pageRowRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Layout.pageRowRadius)
                    .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
            )
    }
}

/// Página con scroll, márgenes fijos y fondo del contenido.
struct PageScroll<Content: View>: View {
    private let spacing: CGFloat
    private let content: Content

    init(spacing: CGFloat = Layout.pageSpacing, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {
                content
            }
            .padding(.horizontal, Layout.pageHPadding)
            .padding(.vertical, Layout.pageVPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.surfaceContent)
    }
}

/// Fila de una página: título a la izquierda y un icono a la derecha.
struct PageRow: View {
    private let title: String
    private let icon: String
    private let action: () -> Void

    init(_ title: String, icon: String, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Layout.pageRowSpacing) {
                Text(title)
                    .font(.paragraph)
                    .foregroundStyle(Theme.textPrimary)

                Spacer(minLength: 0)

                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Layout.pageRowIconSize, height: Layout.pageRowIconSize)
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.horizontal, Layout.pageRowHPadding)
            .padding(.vertical, Layout.pageRowVPadding)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Párrafo de una página dentro de una tarjeta, con ancho de lectura.
struct PageText: View {
    private let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        PageCard {
            Text(text)
                .font(.pageText)
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(Layout.pageTextLineSpacing)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: Layout.pageTextWidth, alignment: .leading)
                .padding(.horizontal, Layout.pageRowHPadding)
                .padding(.vertical, Layout.pageRowVPadding)
        }
    }
}

/// Fila de una página con un icono en recuadro, título y explicación.
struct PageIconRow: View {
    private let icon: String
    private let title: String
    private let detail: String

    init(icon: String, title: String, detail: String) {
        self.icon = icon
        self.title = title
        self.detail = detail
    }

    var body: some View {
        HStack(alignment: .top, spacing: Layout.pageRowSpacing) {
            Image(systemName: icon)
                .font(.system(size: Layout.pageIconSize))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: Layout.pageIconBoxSize, height: Layout.pageIconBoxSize)
                .background(
                    Theme.inputBackground,
                    in: RoundedRectangle(cornerRadius: Layout.pageIconBoxRadius)
                )

            VStack(alignment: .leading, spacing: Layout.pageIconTitleSpacing) {
                Text(title)
                    .font(.actionTitle)
                    .foregroundStyle(Theme.textPrimary)

                Text(detail)
                    .font(.rowDetail)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, Layout.pageRowHPadding)
        .padding(.vertical, Layout.pageRowVPadding)
    }
}
