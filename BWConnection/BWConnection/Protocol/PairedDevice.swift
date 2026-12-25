import Foundation

/// Dispositivo emparejado que reporta el auricular.
struct PairedDevice: Identifiable {
    let index: Int
    let name: String
    let active: Bool

    var id: Int { index }
}

extension PairedDevice {
    /// Payload de `05:04`: mapa con la MAC en la clave 1, el nombre en la 2 y si es la
    /// fuente activa en la 3.
    static func parse(_ payload: MessagePack.Value?, index: Int) -> PairedDevice? {
        guard case .map(let pairs)? = payload else { return nil }

        var name: String?
        var active = false

        for (key, value) in pairs {
            switch key.intValue {
            case 2: name = value.stringValue
            case 3: active = value.boolValue ?? false
            default: break
            }
        }

        guard let name else { return nil }
        return PairedDevice(index: index, name: name, active: active)
    }
}
