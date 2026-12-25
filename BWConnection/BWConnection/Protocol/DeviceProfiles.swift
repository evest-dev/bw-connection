import Foundation

/// Todo lo que se sabe de un modelo de auricular.
///
/// La tabla `DeviceProfiles.all` es el único sitio donde hay datos de un modelo.
/// Añadir uno es añadir una entrada aquí y su imagen al catálogo de recursos.
struct DeviceProfile: Equatable {
    /// Identificador corto del modelo, por ejemplo `px8-s2`.
    let id: String

    /// Nombre que se muestra, por ejemplo `Px8 S2`.
    let name: String

    /// Nombre del recurso de imagen, si el modelo tiene ilustración propia.
    let illustration: String?

    /// Nombres con los que el auricular se anuncia por BLE, en minúsculas.
    let announcedNames: [String]

    /// Fragmentos que identifican el modelo dentro del nombre local (`05:01`), en minúsculas.
    let localNamePatterns: [String]

    /// Número que espera el auricular para cada modo de control ambiental.
    let ancValues: [ANCMode: Int]

    /// Número de bandas de ecualización que expone.
    let equalizerBands: Int
    
    /// `true` cuando los valores se han visto en un dispositivo real.
    let verified: Bool

    /// Número que hay que enviar al auricular para un modo.
    func ancValue(for mode: ANCMode) -> Int? {
        ancValues[mode]
    }

    /// Modo que corresponde a un número que devuelve el auricular.
    func ancMode(for value: Int) -> ANCMode? {
        ancValues.first { $0.value == value }?.key
    }

    /// El nombre anunciado corresponde a este modelo.
    func matchesAnnouncedName(_ text: String) -> Bool {
        announcedNames.contains(text.lowercased())
    }

    fileprivate static func normalize(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "_", with: " ")
    }
}

enum DeviceProfiles {
    /// Valores observados en el PX7 S2, firmware `0.0.0(19.0.7.0)`.
    private static let s2Anc: [ANCMode: Int] = [
        .off: 1,
        .noiseCancellation: 2,
        .passThrough: 3,
    ]

    /// El Px7 S3 usa 0, 1 y 2 según la documentación del fork, sin confirmar.
    private static let s3Anc: [ANCMode: Int] = [
        .off: 0,
        .noiseCancellation: 1,
        .passThrough: 2,
    ]

    /// La tabla de modelos. Un modelo nuevo es una entrada más aquí.
    static let all: [DeviceProfile] = [
        DeviceProfile(
            id: "px7-s2", name: "Px7 S2", illustration: "px7-s2",
            announcedNames: ["le_bwhp"],
            localNamePatterns: ["px7 s2", "px7s2"],
            ancValues: s2Anc, equalizerBands: 2, verified: true),
        DeviceProfile(
            id: "px7-s3", name: "Px7 S3", illustration: "px7-s3",
            announcedNames: ["le_bwhd"],
            localNamePatterns: ["px7 s3", "px7s3"],
            ancValues: s3Anc, equalizerBands: 3, verified: false),
        DeviceProfile(
            id: "px8", name: "Px8", illustration: "px8",
            announcedNames: ["le_bwha"],
            localNamePatterns: ["px8"],
            ancValues: s2Anc, equalizerBands: 2, verified: false),
        DeviceProfile(
            id: "px8-s2", name: "Px8 S2", illustration: "px8-s2",
            announcedNames: [],
            localNamePatterns: ["px8 s2", "px8s2"],
            ancValues: s2Anc, equalizerBands: 2, verified: false),
    ]

    /// Perfil para un auricular cuyo modelo no se reconoce: se usan los valores medidos
    /// en el PX7 S2 para que el control ambiental siga funcionando.
    static let fallback = DeviceProfile(
        id: "unknown", name: "Auricular", illustration: nil,
        announcedNames: [], localNamePatterns: [],
        ancValues: s2Anc, equalizerBands: 2, verified: false)

    /// Perfil que corresponde a un nombre anunciado (cómo se identifica por BLE).
    static func profile(forAdvertised name: String) -> DeviceProfile? {
        all.first { $0.matchesAnnouncedName(name) }
    }

    /// Perfil que corresponde a un nombre local (`05:01`).
    
    /// Gana el patrón más largo: `px8 s2` antes que `px8`.
    static func profile(forLocalName name: String) -> DeviceProfile {
        let normalized = DeviceProfile.normalize(name)
        var best: (profile: DeviceProfile, length: Int)?

        for profile in all {
            for pattern in profile.localNamePatterns {
                let candidate = DeviceProfile.normalize(pattern)
                if normalized.contains(candidate), candidate.count > (best?.length ?? 0) {
                    best = (profile, candidate.count)
                }
            }
        }

        return best?.profile ?? fallback
    }

    /// Perfil con un identificador dado.
    static func profile(id: String) -> DeviceProfile {
        all.first { $0.id == id } ?? fallback
    }

    /// El nombre anunciado pertenece a un auricular de la familia.
    static func isHeadphone(_ name: String) -> Bool {
        profile(forAdvertised: name) != nil
    }
}
