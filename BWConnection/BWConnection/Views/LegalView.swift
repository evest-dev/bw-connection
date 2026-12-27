import AppKit
import SwiftUI

/// Legal: privacidad, licencias de terceros y marcas.
struct LegalView: View {
    private enum Route: Equatable {
        case main
        case licenses
        case license(String)
    }

    @State private var route: Route = .main

    var body: some View {
        switch route {
        case .main:
            main
        case .licenses:
            licensesList
        case .license(let name):
            licenseDetail(name)
        }
    }

    // MARK: - Pantalla principal

    /// Privacidad, marcas y licencias.
    private var main: some View {
        PageScroll {
            Text("Legal")
                .font(.pageTitle)
                .foregroundStyle(Theme.textPrimary)
                .padding(.bottom, 4)

            PageGroup("PRIVACIDAD") {
                PageText(LegalContents.shared.privacy)
            }

            PageGroup("MARCAS") {
                PageText(LegalContents.shared.trademarks)
            }

            PageGroup("LICENCIAS") {
                PageCard {
                    PageRow("Licencias de código abierto", icon: "chevron-right") {
                        route = .licenses
                    }
                }
            }
        }
    }

    // MARK: - Lista de licencias

    /// Licencias de los componentes de terceros incluidas en la aplicación.
    private var licensesList: some View {
        PageScroll(spacing: Layout.pageDetailSpacing) {
            header("Licencias de código abierto") { route = .main }

            PageGroup("LICENCIAS") {
                PageCard {
                    ForEach(Array(entries.enumerated()), id: \.element.name) { index, entry in
                        if index > 0 {
                            Divider().overlay(Theme.border)
                        }
                        PageRow(entry.name, icon: "chevron-right") {
                            route = .license(entry.name)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Detalle de una licencia

    /// Texto de la licencia elegida, con vuelta a la lista.
    private func licenseDetail(_ name: String) -> some View {
        PageScroll(spacing: Layout.pageDetailSpacing) {
            header(name) { route = .licenses }

            if let entry = entries.first(where: { $0.name == name }) {
                PageCard {
                    Text(entry.license)
                        .font(.licenseText)
                        .foregroundStyle(Theme.textSecondary)
                        .lineSpacing(Layout.pageTextLineSpacing)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: Layout.pageTextWidth, alignment: .leading)
                        .padding(.horizontal, Layout.pageRowHPadding)
                        .padding(.vertical, Layout.pageRowVPadding)
                }
            }
        }
    }

    // MARK: - Piezas

    /// Título de una pantalla interior con el botón de volver.
    private func header(_ title: String, onBack: @escaping () -> Void) -> some View {
        ZStack {
            Text(title)
                .font(.pageHeader)
                .foregroundStyle(Theme.textPrimary)

            HStack {
                Button(action: onBack) {
                    Image("chevron-right")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .rotationEffect(.degrees(180))
                        .frame(
                            width: Layout.pageBackChevronSize,
                            height: Layout.pageBackChevronSize
                        )
                        .foregroundStyle(Theme.textPrimary)
                        .frame(
                            width: Layout.pageBackButtonSize,
                            height: Layout.pageBackButtonSize
                        )
                        .background(Theme.inputBackground, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)

                Spacer()
            }
        }
    }

    // MARK: - Lectura de los avisos

    private struct Entry {
        let name: String
        let license: String
    }

    /// Cada sección `## Nombre` tiene una introducción y un bloque de licencia.
    private var entries: [Entry] {
        guard
            let url = Bundle.main.url(forResource: "ThirdPartyNotices", withExtension: "md"),
            let text = try? String(contentsOf: url, encoding: .utf8)
        else { return [] }

        var entries: [Entry] = []
        var name: String?
        var license: [String] = []
        var inLicense = false

        func close() {
            guard let current = name else { return }
            entries.append(Entry(name: current, license: reflow(license)))
        }

        for line in text.components(separatedBy: "\n") {
            if line.hasPrefix("## ") {
                close()
                name = String(line.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                license = []
                inLicense = false
            } else if line.hasPrefix("```") {
                inLicense.toggle()
            } else if name != nil, inLicense {
                license.append(line)
            }
        }
        close()

        return entries
    }

    /// El archivo viene cortado a mano. Cada párrafo es una sola línea para que
    /// el ancho lo decida la ventana y no el corte original.
    private func reflow(_ lines: [String]) -> String {
        var paragraphs: [String] = []
        var current: [String] = []

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty {
                if !current.isEmpty {
                    paragraphs.append(current.joined(separator: " "))
                    current = []
                }
            } else {
                current.append(trimmed)
            }
        }
        if !current.isEmpty {
            paragraphs.append(current.joined(separator: " "))
        }

        return paragraphs.joined(separator: "\n\n")
    }
}
