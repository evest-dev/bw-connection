import AppKit
import SwiftUI

/// Ayuda: la ficha del producto y el enlace a soporte.
struct HelpView: View {
    let profile: DeviceProfile
    /// Nombre local del auricular; vacío mientras no se conoce.
    let name: String

    /// Nombre reconocido por la tabla de modelos.
    private var isRecognized: Bool { profile.id != DeviceProfiles.fallback.id }

    /// El auricular ya dijo cómo se llama.
    private var isLinked: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    /// Ilustración del modelo o el icono genérico cuando no se reconoce.
    private var illustration: String { profile.illustration ?? "headphones" }

    /// Frase de la ficha según lo que se sepa del auricular.
    private var productDescription: String {
        if isRecognized { return "Todo lo que necesita saber sobre su nuevo producto." }
        return isLinked
            ? "No se reconoce el modelo de este auricular."
            : "Vincula el auricular para ver su ficha."
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.pageSpacing) {
                header
                productCard

                featuresSection

                PageGroup("SOPORTE") {
                    supportRow
                }
            }
            .padding(.horizontal, Layout.pageHPadding)
            .padding(.vertical, Layout.pageVPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.surfaceContent)
    }

    /// Lista de lo que hace cada parte de la aplicación.
    private var featuresSection: some View {
        PageGroup("LA APP") {
            PageCard {
                ForEach(Array(HelpFeatures.all.enumerated()), id: \.offset) { index, feature in
                    if index > 0 {
                        Divider().overlay(Theme.border)
                    }
                    featureRow(feature)
                }
            }
        }
    }

    /// Fila de la lista de funciones: nombre y explicación.
    private func featureRow(_ feature: HelpFeature) -> some View {
        VStack(alignment: .leading, spacing: Layout.featureRowSpacing) {
            Text(feature.title)
                .font(.actionTitle)
                .foregroundStyle(Theme.textPrimary)

            Text(feature.detail)
                .font(.rowDetail)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Layout.featureRowHPadding)
        .padding(.vertical, Layout.featureRowVPadding)
    }

    /// Título de la página y pregunta de entrada.
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Ayuda")
                .font(.pageTitle)
                .foregroundStyle(Theme.textPrimary)

            Text("¿En qué podemos ayudarle?")
                .font(.pageSubtitle)
                .foregroundStyle(Theme.textSecondary)
        }
    }

    /// Ficha del modelo conectado con su ilustración.
    private var productCard: some View {
        VStack(alignment: .leading, spacing: Layout.helpCardTextSpacing) {
            Text(isRecognized ? profile.name : "Auricular")
                .font(.helpCardTitle)
                .foregroundStyle(Theme.textPrimary)

            Text(productDescription)
                .font(.paragraph)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.leading, Layout.helpCardLeading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: Layout.helpCardHeight)
        .background(
            Theme.surfaceProminent, in: RoundedRectangle(cornerRadius: Layout.cardRadius)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
        )
        // Anclada arriba para que sobresalga del borde superior de la tarjeta.
        .overlay(alignment: .topTrailing) {
            Image(illustration)
                .renderingMode(isRecognized ? .original : .template)
                .resizable()
                .scaledToFit()
                .frame(height: Layout.helpIllustrationHeight)
                .foregroundStyle(Theme.textSecondary)
                .offset(y: Layout.helpIllustrationOffset)
                .padding(.trailing, Layout.helpIllustrationTrailing)
        }
    }

    /// Abrir la página de soporte en el navegador.
    private var supportRow: some View {
        Button {
            NSWorkspace.shared.open(Links.support)
        } label: {
            HStack(spacing: Layout.pageRowSpacing) {
                Image("file-text")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Layout.supportIconSize, height: Layout.supportIconSize)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: Layout.supportIconBox, height: Layout.supportIconBox)
                    .background(Theme.inputBackground)
                    .clipShape(RoundedRectangle(cornerRadius: Layout.supportIconRadius))

                Text("Soporte online")
                    .font(.paragraph)
                    .foregroundStyle(Theme.textPrimary)

                Spacer(minLength: 0)

                Image("external-link")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Layout.supportExternalSize, height: Layout.supportExternalSize)
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.horizontal, Layout.pageRowHPadding)
            .padding(.vertical, Layout.supportRowVPadding)
            .background(
                Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.pageRowRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Layout.pageRowRadius)
                    .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
            )
            .contentShape(RoundedRectangle(cornerRadius: Layout.pageRowRadius))
        }
        .buttonStyle(.plain)
    }
}
