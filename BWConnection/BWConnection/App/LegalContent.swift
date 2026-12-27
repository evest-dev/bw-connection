import Foundation

/// Textos legales que muestra la página de Legal.
struct LegalContent: Decodable {
    let privacy: String
    let trademarks: String
}

/// Origen de los textos legales de la aplicación.
enum LegalContents {
    /// Lee los textos de `legal.json`, incluido en el paquete de la aplicación.
    static let shared: LegalContent = {
        guard
            let url = Bundle.main.url(forResource: "legal", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let content = try? JSONDecoder().decode(LegalContent.self, from: data)
        else { return LegalContent(privacy: "", trademarks: "") }

        return content
    }()
}
