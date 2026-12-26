import Foundation
import Observation

/// Servicios que viven lo que dura la aplicación, no lo que dura una ventana.
@Observable
final class AppSession {
    let client: BWClient
    let device: DeviceState

    init() {
        let client = BWClient()
        self.client = client
        device = DeviceState(client: client)
    }
}
