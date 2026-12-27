import SwiftUI

/// Colores de la interfaz, con su nombre por lo que hacen y no por cómo se ven.
///
/// Cada color vive en `Assets.xcassets` con su valor para el modo claro y para el oscuro;
/// las vistas usan el nombre y nunca escriben un color a mano.
enum Theme {
    // Superficies
    static let surface = Color("surface")
    static let surfaceElevated = Color("surfaceElevated")
    static let surfaceContent = Color("surfaceContent")
    static let surfaceProminent = Color("surfaceProminent")
    static let border = Color("border")
    static let sidebar = Color("sidebar")
    static let navActive = Color("navActive")
    static let inputBackground = Color("inputBackground")
    static let pillBorder = Color("pillBorder")
    static let checkBackground = Color("checkBackground")
    static let skeleton = Color("skeleton")

    // Panel de la barra
    static let panelCard = Color("panelCard")
    static let panelBorder = Color("panelBorder")
    static let panelControl = Color("panelControl")

    // Acento
    static let accent = Color("accent")
    static let accentNoiseCircle = Color("accentNoiseCircle")
    static let accentSensitivityCircle = Color("accentSensitivityCircle")
    static let controlInactive = Color("controlInactive")
    static let sensitivityInactive = Color("sensitivityInactive")

    // Texto
    static let textPrimary = Color("textPrimary")
    static let textSecondary = Color("textSecondary")
    static let textSection = Color("textSection")
    static let textSubtitle = Color("textSubtitle")
    static let textMuted = Color("textMuted")

    // Indicadores
    static let gaugeDot = Color("gaugeDot")
    static let gaugeDotInactive = Color("gaugeDotInactive")
}
