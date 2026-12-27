import Foundation

/// Enlaces externos que abre la aplicación.
enum Links {
    /// Soporte por producto, en la web de Bowers & Wilkins.
    static let support = URL(
        string: "https://www.bowerswilkins.com/en/support/support-by-product.html")!

    /// Política de privacidad.
    static let privacy = URL(
        string: "https://www.bowerswilkins.com/en/privacy-policy.html")!

    /// Acuerdo del Usuario: licencia de usuario final.
    static let terms = URL(
        string: "https://www.bowerswilkins.com/en/support/formation-end-user-license-agreement.html")!
}
