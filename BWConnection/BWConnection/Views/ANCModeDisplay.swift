import Foundation

/// Textos y orden de los modos de control ambiental en la interfaz.
extension ANCMode {
    /// Orden en que se muestran los tres modos.
    static var displayOrder: [ANCMode] { [.noiseCancellation, .passThrough, .off] }

    var title: String {
        switch self {
        case .noiseCancellation: "Cancelación de ruido"
        case .passThrough: "Modo ambiente"
        case .off: "Desactivado"
        }
    }

    var detail: String {
        switch self {
        case .noiseCancellation:
            "Bloquea el ruido ambiente de manera adaptativa basándose en su entorno."
        case .passThrough:
            "Deja pasar el sonido del entorno sin bloquearlo."
        case .off:
            "Sin procesado del ruido ambiente."
        }
    }

    /// Rótulo corto del botón, en dos líneas si hace falta.
    var shortTitle: String {
        switch self {
        case .noiseCancellation: "CANCELACIÓN\nDE RUIDO"
        case .passThrough: "AMBIENTE"
        case .off: "DESACTIVAR"
        }
    }

    /// Recurso de imagen del modo.
    var symbol: String {
        switch self {
        case .noiseCancellation: "anc-cancel"
        case .passThrough: "anc-ambient"
        case .off: "anc-off"
        }
    }
}
