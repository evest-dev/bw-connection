import SwiftUI

/// Barra lateral: los grupos de secciones de la aplicación.
struct SidebarView: View {
    @Binding var selection: AppSection
    let isConnected: Bool
    let deviceName: String
    let battery: String?
    let version: String

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.sidebarGroupGap) {
            if isConnected {
                group("AURICULARES") {
                    row(
                        section: .device,
                        title: deviceName.isEmpty ? "Auricular" : deviceName,
                        detail: battery.map { "Batería \($0) %" },
                        symbol: "headphones"
                    )
                }
            }

            group("CONEXIÓN") {
                row(section: .pair, title: "Emparejar", symbol: "lucide-plus")
            }

            group("APP") {
                row(section: .help, title: "Ayuda", symbol: "circle-question-mark")
                row(section: .legal, title: "Legal", symbol: "file-text")
                versionRow
            }

            group("DESARROLLO") {
                row(section: .diagnostics, title: "Diagnóstico", symbol: "terminal")
            }

            Spacer()
        }
        .padding(.vertical, Layout.sidebarPadding)
        .frame(width: Layout.sidebarWidth)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Theme.sidebar)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Theme.border)
                .frame(width: Layout.borderWidth)
        }
    }

    // MARK: - Piezas

    private func group<Content: View>(
        _ title: String, @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: Layout.sidebarGroupSpacing) {
            Text(title)
                .font(.sectionLabel)
                .tracking(Layout.sectionLabelTracking)
                .foregroundStyle(Theme.textSection)
                .padding(.horizontal, Layout.sidebarRowPadding)

            VStack(spacing: Layout.sidebarRowGap) {
                content()
            }
        }
        .padding(.horizontal, Layout.sidebarPadding)
    }

    private func row(
        section: AppSection, title: String, detail: String? = nil, symbol: String
    ) -> some View {
        Button {
            selection = section
        } label: {
            HStack(spacing: Layout.sidebarRowSpacing) {
                icon(symbol, active: selection == section)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.navMain)
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)

                    if let detail {
                        Text(detail)
                            .font(.navDetail)
                            .foregroundStyle(Theme.textSection)
                    }
                }

                Spacer(minLength: 0)

                Image("chevron-right")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Layout.sidebarChevronSize, height: Layout.sidebarChevronSize)
                    .foregroundStyle(Theme.textMuted)
            }
            .padding(.horizontal, Layout.sidebarRowPadding)
            .padding(.vertical, Layout.sidebarRowVertical)
            .background(
                RoundedRectangle(cornerRadius: Layout.sidebarRowRadius)
                    .fill(selection == section ? Theme.navActive : Color.clear)
            )
            .contentShape(RoundedRectangle(cornerRadius: Layout.sidebarRowRadius))
        }
        .buttonStyle(.plain)
    }

    private var versionRow: some View {
        Button {
            selection = .version
        } label: {
            HStack(spacing: Layout.sidebarRowSpacing) {
                icon("lucide-info", active: selection == .version)

                Text("Versión")
                    .font(.navMain)
                    .foregroundStyle(Theme.textPrimary)

                Spacer(minLength: 0)

                Text(version)
                    .font(.mono)
                    .foregroundStyle(Theme.textSection)
            }
            .padding(.horizontal, Layout.sidebarRowPadding)
            .padding(.vertical, Layout.sidebarRowVertical)
            .background(
                RoundedRectangle(cornerRadius: Layout.sidebarRowRadius)
                    .fill(selection == .version ? Theme.navActive : Color.clear)
            )
            .contentShape(RoundedRectangle(cornerRadius: Layout.sidebarRowRadius))
        }
        .buttonStyle(.plain)
    }

    private func icon(_ name: String, active: Bool) -> some View {
        Image(name)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: Layout.sidebarIconSize, height: Layout.sidebarIconSize)
            .foregroundStyle(active ? Theme.accent : Theme.textSecondary)
            .frame(width: Layout.sidebarIconFrame)
    }
}
