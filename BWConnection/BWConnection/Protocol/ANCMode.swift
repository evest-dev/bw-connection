import Foundation

/// Los tres modos de control ambiental del auricular.
///
/// El número que hay que enviar al auricular no está aquí: depende del modelo y vive en
/// `DeviceProfiles` (1, 2 y 3 en el Px7 S2; 0, 1 y 2 en el Px7 S3).
enum ANCMode: String, CaseIterable, Identifiable {
    case off
    case noiseCancellation
    case passThrough

    var id: String { rawValue }
}
