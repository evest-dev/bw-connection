import SwiftUI

/// Versión: qué incluye la versión instalada.
struct VersionView: View {
    let version: String

    var body: some View {
        PageScroll {
            HStack(alignment: .firstTextBaseline, spacing: Layout.versionGap) {
                Text("Versión")
                    .font(.pageTitle)
                    .foregroundStyle(Theme.textPrimary)

                Text(version)
                    .font(.detailValue)
                    .foregroundStyle(Theme.textSecondary)
            }

            ForEach(VersionContents.groups, id: \.title) { group in
                PageGroup(group.title) {
                    PageCard {
                        ForEach(Array(group.items.enumerated()), id: \.offset) { index, item in
                            if index > 0 {
                                Divider().overlay(Theme.border)
                            }
                            PageIconRow(
                                icon: item.icon, title: item.title, detail: item.detail)
                        }
                    }
                }
            }
        }
    }
}
