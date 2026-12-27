import Foundation

/// Una función de la aplicación que se describe en Ayuda.
struct HelpFeature: Decodable {
    let icon: String
    let title: String
    let detail: String
}

/// Lista de funciones que muestra la página de Ayuda.
enum HelpFeatures {
    /// Lee la lista de `help-features.json`, incluido en el paquete de la aplicación.
    static let all: [HelpFeature] = {
        guard
            let url = Bundle.main.url(forResource: "help-features", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let features = try? JSONDecoder().decode([HelpFeature].self, from: data)
        else { return [] }

        return features
    }()
}
