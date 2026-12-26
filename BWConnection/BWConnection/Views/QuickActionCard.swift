import SwiftUI

/// Acción rápida: qué hace el botón físico del auricular.
struct QuickActionCard: View {
    let state: DeviceState

    @State private var isOpen = false
    /// Alto del botón, para colgar el desplegable justo debajo.
    @State private var controlHeight: CGFloat = 48

    /// El auricular devuelve esta lectura como booleana; la relación entre el valor y
    /// el nombre del modo es una deducción, no está confirmada en hardware.
    private var current: Bool { state.quickAction ?? false }
    private var noReading: Bool { state.quickAction == nil }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            Text("ACCIÓN RÁPIDA")
                .font(.sectionLabel)
                .tracking(Layout.sectionLabelTracking)
                .foregroundStyle(Theme.textSecondary)

            Text("Personalice la acción del botón Quick Action situado en su casco izquierdo.")
                .font(.paragraph)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 10)

            selector
        }
        .padding(Layout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            // El borde va en el fondo: si no, cruzaría el desplegable.
            ZStack {
                RoundedRectangle(cornerRadius: Layout.cardRadius).fill(Theme.surfaceElevated)
                RoundedRectangle(cornerRadius: Layout.cardRadius)
                    .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
            }
        }
    }

    private var selector: some View {
        Button {
            isOpen.toggle()
        } label: {
            HStack(spacing: 8) {
                Text(noReading ? "—" : (current ? "Asistente de voz" : "Control ambiental"))
                    .font(.quickActionValue)
                    .foregroundStyle(Theme.textPrimary)

                Spacer(minLength: 0)

                Image("chevron-right")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .rotationEffect(.degrees(isOpen ? -90 : 90))
                    .frame(width: Layout.quickActionChevronSize, height: Layout.quickActionChevronSize)
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.horizontal, Layout.quickActionHPadding)
            .padding(.vertical, Layout.quickActionVPadding)
            .background(Theme.inputBackground, in: RoundedRectangle(cornerRadius: Layout.quickActionRadius))
            .contentShape(RoundedRectangle(cornerRadius: Layout.quickActionRadius))
        }
        .buttonStyle(.plain)
        .background(
            GeometryReader { proxy in
                Color.clear
                    .onAppear { controlHeight = proxy.size.height }
                    .onChange(of: proxy.size.height) { _, height in controlHeight = height }
            }
        )
        .overlay(alignment: .topLeading) {
            if isOpen {
                VStack(spacing: 0) {
                    option("Control ambiental", selected: !current) {
                        await state.setQuickAction(false)
                    }
                    option("Asistente de voz", selected: current) {
                        await state.setQuickAction(true)
                    }
                }
                .padding(.vertical, Layout.quickActionOptionGap)
                .background(
                    Theme.inputBackground, in: RoundedRectangle(cornerRadius: Layout.quickActionListRadius)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Layout.quickActionListRadius)
                        .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
                )
                .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
                .offset(y: controlHeight + Layout.quickActionListGap)
            }
        }
    }

    private func option(
        _ title: String, selected: Bool, action: @escaping () async -> Void
    ) -> some View {
        Button {
            isOpen = false
            Task { await action() }
        } label: {
            HStack(spacing: 8) {
                Text(title)
                    .font(.paragraph)
                    .foregroundStyle(Theme.textPrimary)

                Spacer(minLength: 0)

                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                }
            }
            .padding(.horizontal, Layout.quickActionOptionHPadding)
            .padding(.vertical, Layout.quickActionOptionVPadding)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
