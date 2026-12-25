import SwiftUI

/// Franja superior de la ventana: el nombre de la app y el punto de estado.
struct TitleBarView: View {
    var body: some View {
        HStack(spacing: 10) {
            Spacer()

            Text("BW CONNECTION")
                .font(.titleBar)
                .tracking(Layout.titleBarTracking)
                .foregroundStyle(Theme.textSection)

            Circle()
                .fill(Theme.accent)
                .frame(width: Layout.statusDotSize, height: Layout.statusDotSize)

            Spacer()
        }
        .padding(.horizontal, Layout.titleBarPadding)
        .frame(height: Layout.titleBarHeight)
        .frame(maxWidth: .infinity)
        .background(Theme.surfaceElevated)
    }
}
