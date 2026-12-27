import Foundation

/// Medidas del diseño. Un solo sitio para todos los números de la interfaz.
enum Layout {
    static let minWidth: CGFloat = 1200
    static let minHeight: CGFloat = 780

    static let sidebarWidth: CGFloat = 256
    static let sidebarPadding: CGFloat = 16
    static let sidebarGroupGap: CGFloat = 24
    static let sidebarGroupSpacing: CGFloat = 8
    static let sidebarRowPadding: CGFloat = 12
    static let sidebarRowSpacing: CGFloat = 12
    static let sidebarRowVertical: CGFloat = 10
    static let sidebarRowGap: CGFloat = 2
    static let sidebarRowRadius: CGFloat = 8
    static let sidebarIconSize: CGFloat = 18
    static let sidebarIconFrame: CGFloat = 20
    static let sidebarChevronSize: CGFloat = 16
    /// 11 pt con 0,14 em en el diseño.
    static let sectionLabelTracking: CGFloat = 1.54
    static let titleBarHeight: CGFloat = 44
    static let titleBarPadding: CGFloat = 16
    static let titleBarTracking: CGFloat = 1.68
    static let statusDotSize: CGFloat = 6
    static let contentPadding: CGFloat = 24
    static let badgeDotSize: CGFloat = 8
    static let badgeHPadding: CGFloat = 12
    static let badgeVPadding: CGFloat = 4
    /// 10 pt con 0,14 em en el diseño.
    static let badgeTracking: CGFloat = 1.4
    /// 10 pt con 0,16 em en el diseño.
    static let brandTracking: CGFloat = 1.6
    static let deviceIllustrationWidth: CGFloat = 96
    static let deviceIllustrationHeight: CGFloat = 146
    static let deviceIllustrationFallback: CGFloat = 120
    static let contentGap: CGFloat = 24
    static let cardGap: CGFloat = 16
    static let controlCircleSize: CGFloat = 56
    static let controlIconSize: CGFloat = 26
    static let controlOptionGap: CGFloat = 8
    static let controlLabelGap: CGFloat = 10
    /// 10,5 pt con 0,06 em en el diseño.
    static let controlTracking: CGFloat = 0.63
    static let cardPadding: CGFloat = 20
    static let cardRadius: CGFloat = 16
    static let borderWidth: CGFloat = 1

    // Tarjeta de conexión
    static let pickerButtonHPadding: CGFloat = 16
    static let pickerButtonVPadding: CGFloat = 10
    static let pickerButtonRadius: CGFloat = 10
    static let pickerButtonGap: CGFloat = 10
    static let pickerDotSize: CGFloat = 8
    static let pickerRowGap: CGFloat = 8
    static let pickerMessageGap: CGFloat = 10

    // Páginas de Ayuda, Legal y Versión
    static let pageHPadding: CGFloat = 96
    static let pageVPadding: CGFloat = 32
    static let pageSpacing: CGFloat = 24
    static let pageDetailSpacing: CGFloat = 20
    static let pageGroupSpacing: CGFloat = 10
    static let pageRowHPadding: CGFloat = 16
    static let pageRowVPadding: CGFloat = 14
    static let pageRowSpacing: CGFloat = 12
    static let pageRowRadius: CGFloat = 12
    static let pageRowIconSize: CGFloat = 13
    static let pageTextWidth: CGFloat = 720
    static let pageTextLineSpacing: CGFloat = 3
    static let pageIconBoxSize: CGFloat = 34
    static let pageIconBoxRadius: CGFloat = 8
    static let pageIconSize: CGFloat = 14
    static let pageIconTitleSpacing: CGFloat = 4
    static let versionGap: CGFloat = 10
    static let pageBackButtonSize: CGFloat = 36
    static let pageBackChevronSize: CGFloat = 14

    // Ayuda
    static let helpCardHeight: CGFloat = 187
    static let helpCardLeading: CGFloat = 40
    static let helpCardTextSpacing: CGFloat = 8
    static let helpIllustrationHeight: CGFloat = 175
    static let helpIllustrationTrailing: CGFloat = 64
    static let helpIllustrationOffset: CGFloat = -8
    static let supportRowVPadding: CGFloat = 11
    static let featureRowHPadding: CGFloat = 16
    static let featureRowVPadding: CGFloat = 12
    static let featureRowSpacing: CGFloat = 4
    static let supportExternalSize: CGFloat = 15

    // Audio del Mac
    static let audioPickerHPadding: CGFloat = 16
    static let audioPickerVPadding: CGFloat = 12
    static let audioPickerGap: CGFloat = 8
    static let audioOptionVPadding: CGFloat = 8
    static let audioOptionGap: CGFloat = 8
    static let audioListGap: CGFloat = 4
    static let audioSliderSpacing: CGFloat = 12
    static let audioIconSize: CGFloat = 12
    static let audioPercentWidth: CGFloat = 38
    static let audioPickerRadius: CGFloat = 12
    static let audioChevronSize: CGFloat = 14

    // Diagnóstico
    static let diagnosticsStatusVPadding: CGFloat = 10
    static let diagnosticsStatusSpacing: CGFloat = 8
    static let diagnosticsPaneSpacing: CGFloat = 12
    static let diagnosticsColumnSpacing: CGFloat = 10
    static let diagnosticsKeyWidth: CGFloat = 56
    static let diagnosticsNameWidth: CGFloat = 190
    static let diagnosticsRowHPadding: CGFloat = 6
    static let diagnosticsRowVPadding: CGFloat = 5
    static let diagnosticsRowRadius: CGFloat = 6
    static let diagnosticsEventsWidth: CGFloat = 420
    static let diagnosticsEventSpacing: CGFloat = 4
    static let diagnosticsListGap: CGFloat = 6
    static let diagnosticsDeviceHPadding: CGFloat = 12
    static let diagnosticsDeviceVPadding: CGFloat = 12
    static let diagnosticsDeviceRadius: CGFloat = 8

    // Renombrar producto y detalles del producto
    static let actionRowHPadding: CGFloat = 20
    static let actionRowVPadding: CGFloat = 14
    static let actionIconSize: CGFloat = 18
    static let actionChevronSize: CGFloat = 13
    static let actionCardVPadding: CGFloat = 4
    static let sheetPadding: CGFloat = 24
    static let renameSheetWidth: CGFloat = 380
    static let detailsSheetWidth: CGFloat = 460
    static let fieldHPadding: CGFloat = 12
    static let fieldVPadding: CGFloat = 10
    static let fieldRadius: CGFloat = 10
    static let detailLabelWidth: CGFloat = 130
    static let detailRowVPadding: CGFloat = 8

    // Sensores
    static let sensorRowHPadding: CGFloat = 20
    static let sensorRowVPadding: CGFloat = 10
    static let sensorIconSize: CGFloat = 18
    static let sensorCardVPadding: CGFloat = 12
    static let sensorDividerHPadding: CGFloat = 20
    static let sensorSectionTop: CGFloat = 16
    static let sensitivityCircleSize: CGFloat = 56
    static let sensitivityDotSize: CGFloat = 3
    static let sensitivityGap: CGFloat = 8
    static let sensitivityLabelGap: CGFloat = 8
    static let sensitivityDotGap: CGFloat = 4
    /// 10 pt con 0,06 em en el diseño.
    static let levelTracking: CGFloat = 0.6

    // Acción rápida
    static let quickActionHPadding: CGFloat = 16
    static let quickActionVPadding: CGFloat = 14
    static let quickActionRadius: CGFloat = 12
    static let quickActionChevronSize: CGFloat = 16
    static let quickActionOptionHPadding: CGFloat = 16
    static let quickActionOptionVPadding: CGFloat = 10
    static let quickActionOptionGap: CGFloat = 4
    static let quickActionListGap: CGFloat = 4
    static let quickActionListRadius: CGFloat = 12

    // Listado de dispositivos emparejados
    static let pairedHPadding: CGFloat = 16
    static let pairedVPadding: CGFloat = 10
    static let pairedRadius: CGFloat = 12
    static let pairedSpacing: CGFloat = 10
    static let pairedGap: CGFloat = 8
    static let pairedNameMaxWidth: CGFloat = 150
    static let pairedCheckSize: CGFloat = 16
    static let pairedInactiveCircle: CGFloat = 14
    static let pairedChevronSize: CGFloat = 14

    // Panel de la barra de menús
    static let panelWidth: CGFloat = 320
    static let panelPadding: CGFloat = 14
    static let panelSpacing: CGFloat = 10
    static let panelCardPadding: CGFloat = 12
    static let panelCardRadius: CGFloat = 18
    static let panelRowSpacing: CGFloat = 12
    static let panelRowTextSpacing: CGFloat = 2
    static let panelBadgeSize: CGFloat = 42
    static let panelBadgeIconSize: CGFloat = 20
    static let panelChevronSize: CGFloat = 15
    static let panelOptionHPadding: CGFloat = 10
    static let panelOptionVPadding: CGFloat = 9
    static let panelOptionRadius: CGFloat = 10
    static let panelOptionSpacing: CGFloat = 10
    static let panelOptionIconSize: CGFloat = 20
    static let panelDetailSpacing: CGFloat = 10
    static let panelDetailHeaderSpacing: CGFloat = 8
    static let panelBackSize: CGFloat = 26
    static let panelBackChevronSize: CGFloat = 12
    static let panelFooterSpacing: CGFloat = 8
    static let panelFooterHPadding: CGFloat = 16
    static let panelFooterVPadding: CGFloat = 8

    // Escala de agudos y graves
    static let toneCardSpacing: CGFloat = 20
    static let toneRowSpacing: CGFloat = 8
    static let gaugeHeight: CGFloat = 14
    static let gaugeDotSize: CGFloat = 6
    static let gaugeHPadding: CGFloat = 8
    static let gaugeTopPadding: CGFloat = 12
    static let gaugeBottomPadding: CGFloat = 2
    static let gaugeLabelHPadding: CGFloat = 2
}
