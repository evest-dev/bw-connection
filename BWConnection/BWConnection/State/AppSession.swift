import Foundation
import Observation

/// Mantener los servicios creados una vez para toda la aplicación, no solo para una ventana.
@Observable
final class AppSession {
    let client: BWClient
    let device: DeviceState
    let audio: AudioService
    let diagnostics: DiagnosticsState

    init() {
        let client = BWClient()
        self.client = client
        device = DeviceState(client: client)
        audio = AudioService()
        diagnostics = DiagnosticsState(client: client)
    }
}
