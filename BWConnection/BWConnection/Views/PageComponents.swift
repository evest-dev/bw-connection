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
            .background(
                Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.pageRowRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Layout.pageRowRadius)
                    .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
            )
    }
}
