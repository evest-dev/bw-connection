import Foundation

/// Un punto de las novedades: icono, título y explicación.
struct VersionItem: Decodable {
    let icon: String
    let title: String
    let detail: String
}

/// Grupo de novedades de la versión: un título y sus puntos.
struct VersionGroup: Decodable {
    let title: String
    let items: [VersionItem]
}

/// Novedades de la versión publicada.
enum VersionContents {
    /// Lee los grupos de `version.json`, incluido en el paquete de la aplicación.
    static let groups: [VersionGroup] = {
        guard
            let url = Bundle.main.url(forResource: "version", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let groups = try? JSONDecoder().decode([VersionGroup].self, from: data)
        else { return [] }

        return groups
    }()
}
