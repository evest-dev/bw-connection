import AppKit
import SwiftUI

/// Ayuda: la ficha del producto y el enlace a soporte.
struct HelpView: View {
    let profile: DeviceProfile
    /// El auricular está enlazado y es salida de audio del Mac.
    let isConnected: Bool

    /// Situación del auricular para la ficha de producto.
    private enum LinkState {
        /// Sin enlazar con el Mac.
        case unlinked
        /// Enlazado, con un modelo que no está en la tabla.
        case unknownModel
        /// Enlazado y con un modelo conocido.
        case recognized
    }

    private var linkState: LinkState {
        guard isConnected else { return .unlinked }
        return profile.id == DeviceProfiles.fallback.id ? .unknownModel : .recognized
    }

    /// Título de la ficha: el modelo o el nombre genérico.
    private var cardTitle: String {
        linkState == .recognized ? profile.name : "Auricular"
    }

    /// Frase de la ficha según el estado del enlace.
    private var productDescription: String {
        switch linkState {
        case .recognized: "Todo lo que necesita saber sobre su nuevo producto."
        case .unknownModel: "No se reconoce el modelo de este auricular."
        case .unlinked: "Vincula el auricular para ver más información."
        }
    }

    /// Ilustración del modelo o la silueta cuando no se reconoce.
    private var illustration: String {
        linkState == .recognized
            ? (profile.illustration ?? "headphones-generic")
            : "headphones-generic"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.pageSpacing) {
                header
                productCard

                if linkState != .unlinked {
                    featuresSection
                    supportSection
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

    /// Enlace a la página de soporte del fabricante.
    private var supportSection: some View {
        PageGroup("SOPORTE") {
            supportRow
        }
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

    /// Ficha del modelo conectado con su ilustración.
    private var productCard: some View {
        VStack(alignment: .leading, spacing: Layout.helpCardTextSpacing) {
            Text(cardTitle)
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
                .renderingMode(linkState == .recognized ? .original : .template)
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
