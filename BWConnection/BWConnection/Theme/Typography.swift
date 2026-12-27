import SwiftUI

/// Tamaños y pesos de texto del diseño. Todos con la fuente del sistema.
extension Font {
    /// Etiqueta de sección: mayúsculas, 11 pt, seminegrita.
    static let sectionLabel = Font.system(size: 11, weight: .semibold)
    /// Título de una página: Ayuda, Legal, Versión (24 pt, seminegrita).
    static let pageTitle = Font.system(size: 24, weight: .semibold)
    /// Entradilla de una página (14 pt).
    static let pageSubtitle = Font.system(size: 14)
    /// Texto de una licencia: monoespaciada de 12 pt.
    static let licenseText = Font.system(size: 12, design: .monospaced)
    /// Párrafo de una página (13 pt).
    static let pageText = Font.system(size: 13)
    /// Título de una pantalla interior (17 pt, seminegrita).
    static let pageHeader = Font.system(size: 17, weight: .semibold)
    /// Título de la tarjeta de producto en Ayuda (20 pt, seminegrita).
    static let helpCardTitle = Font.system(size: 20, weight: .semibold)
    /// Título de producto.
    static let productTitle = Font.system(size: 16, weight: .semibold)
    /// Título de fila.
    static let rowTitle = Font.system(size: 15.5, weight: .medium)
    /// Texto descriptivo.
    static let body = Font.system(size: 12.5)
    /// Texto secundario de una fila.
    static let rowDetail = Font.system(size: 12.5)
    /// Etiqueta de botón.
    static let buttonLabel = Font.system(size: 13.5, weight: .medium)
    /// Navegación principal.
    static let navMain = Font.system(size: 13, weight: .medium)
    /// Navegación secundaria.
    static let navDetail = Font.system(size: 11)
    /// Etiqueta de control ambiental: mayúsculas.
    static let controlLabel = Font.system(size: 10.5, weight: .bold)
    /// Etiqueta de sensibilidad: mayúsculas.
    static let sensitivityLabel = Font.system(size: 11.5, weight: .semibold)
    /// Nombre de la app en la barra de título, en mayúsculas.
    static let titleBar = Font.system(size: 12, weight: .medium)
    /// Párrafo de texto corrido (13,5 pt).
    static let paragraph = Font.system(size: 13.5)
    /// Valor de la acción rápida (15 pt).
    static let quickActionValue = Font.system(size: 15)
    /// Nombre de un dispositivo en el listado de emparejados (13,5 pt, medium).
    static let pairedLabel = Font.system(size: 13.5, weight: .medium)
    /// Título de una fila de acción (14 pt, medium).
    static let actionTitle = Font.system(size: 14, weight: .medium)
    /// Texto de un campo de escritura (14 pt).
    static let fieldText = Font.system(size: 14)
    /// Valor corto en monoespaciada (11 pt): batería y porcentaje.
    static let valueText = Font.system(size: 11, design: .monospaced)
    /// Etiqueta pequeña de monoespaciada (9,5 pt): «Bluetooth».
    static let tag = Font.system(size: 9.5, design: .monospaced)
    /// Botón de un modal (13 pt, medium).
    static let sheetButton = Font.system(size: 13, weight: .medium)
    /// Valor monoespaciado de una ficha (12,5 pt).
    static let detailValue = Font.system(size: 12.5, design: .monospaced)
    /// Nivel de sensibilidad: BAJO, NORMAL, ALTO.
    static let levelLabel = Font.system(size: 10, weight: .bold)
    /// Etiqueta de valor de la escala (11 pt).
    static let gaugeLabel = Font.system(size: 11)
    /// Nombre del auricular en el panel de la barra (14 pt, seminegrita).
    static let panelTitle = Font.system(size: 14, weight: .semibold)
    /// Título de una fila del panel de la barra (13,5 pt, seminegrita).
    static let panelRowTitle = Font.system(size: 13.5, weight: .semibold)
    /// Texto secundario del panel de la barra (11,5 pt).
    static let panelDetail = Font.system(size: 11.5)
    /// Opción de una lista del panel (13 pt).
    static let panelOption = Font.system(size: 13)
    /// Título de un detalle del panel (13,5 pt, seminegrita).
    static let panelDetailTitle = Font.system(size: 13.5, weight: .semibold)
    /// Botón del pie del panel (12,5 pt, medium).
    static let panelButton = Font.system(size: 12.5, weight: .medium)
    /// Cifras y textos cortos en monoespaciada.
    static let mono = Font.system(size: 10, weight: .semibold, design: .monospaced)
}
