import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 0) {
            TitleBarView()
            Divider().overlay(Theme.border)

            Text("BW Connection")
                .font(.rowTitle)
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.surfaceContent)
        }
    }
}
