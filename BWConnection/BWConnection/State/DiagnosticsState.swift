import Foundation
import Observation

/// Estado de la pantalla de diagnóstico. La tabla es el estado actual del auricular:
/// se llena al conectar y se actualiza con cada trama que llega.
@Observable
final class DiagnosticsState {
    struct Row: Identifiable {
        let command: BWRPCCommand
        var text: String = "—"
        var failed: Bool = false
        var updatedAt: Date?
        var isFresh: Bool = false
        var unsupported: Bool = false

        var id: String { command.key }
    }

    struct Event: Identifiable {
        let id = UUID()
        let time: Date
        let key: String
        let name: String
        let text: String
        let isNotification: Bool
    }

    let client: BWClient
    var bluetooth: BluetoothService { client.bluetooth }

    /// Nombre que el auricular reporta por `05:01`. Vacío hasta que lo dice.
    var deviceName: String { nameFromDevice ?? "" }

    private(set) var rows: [Row] = BWRPCCatalog.all.map { Row(command: $0) }
    private(set) var events: [Event] = []
    private(set) var isProbing = false
    /// Bandas de EQ que el dispositivo confirma. `nil` mientras no se sepa.
    private(set) var equalizerBands: Int?
    /// Nombre que el auricular reporta por `05:01`. Llega después de conectar.
    private(set) var nameFromDevice: String?
    private(set) var pairedDevices: [PairedDevice] = []

    private var toneControlResponds = false
    private var isEnumerating = false

    init(client: BWClient) {
        self.client = client
        client.observe { [weak self] message in
            self?.handle(message)
        }
    }

    /// Leer todos los comandos. Las filas se actualizan solas al llegar cada respuesta.
    func probeAll(force: Bool = false) async {
        guard bluetooth.isReady, !isProbing else { return }
        isProbing = true
        defer { isProbing = false }

        var pairedCountKnown = false

        for command in BWRPCCatalog.all {
            // Esta lectura exige índice: se resuelve aquí, en su sitio del recorrido.
            if command.key == "05:04" {
                mark(command.key, text: "leyendo…", failed: false)
                pairedCountKnown = await readPairedDevices()
                continue
            }
            // El número de emparejados ya se leyó para enumerarlos.
            if command.key == "05:0B", pairedCountKnown { continue }
            if !force, isUnsupported(command.key) { continue }

            if await client.exchange(command) == nil {
                mark(command.key, text: "sin respuesta", failed: true)
            }
        }
    }

    /// `05:0B` da el número de emparejados y `05:04` exige el índice de cada uno.
    @discardableResult
    private func readPairedDevices() async -> Bool {
        pairedDevices = []

        let countCommand = BWRPCCommand(
            namespace: 0x05, commandID: 0x0B, name: "Número de emparejados")
        guard let reply = await client.exchange(countCommand),
            let count = reply.payload?.intValue, count > 0
        else { return false }

        let read = BWRPCCommand(namespace: 0x05, commandID: 0x04, name: "Dispositivo emparejado")
        isEnumerating = true
        for index in 0..<min(count, 8) {
            guard let message = await client.exchange(read, payload: .int(index)),
                message.succeeded, let device = PairedDevice.parse(message.payload, index: index)
            else { continue }

            pairedDevices.append(device)

            // En cuanto aparece la fuente activa se escribe la fila, sin esperar al resto.
            if device.active {
                mark(read.key, text: device.name, failed: false)
            }
        }
        isEnumerating = false

        if pairedDevices.first(where: { $0.active }) == nil {
            mark(read.key, text: "ninguno", failed: false)
        }
        return true
    }

    // MARK: - Llegada de datos

    /// Registra cada trama y actualiza la fila de su comando.
    private func handle(_ message: BWRPCMessage) {
        let text = describe(message)
        events.append(
            Event(
                time: Date(),
                key: message.command.key,
                name: message.command.name,
                text: text,
                isNotification: message.kind == .notification
            ))
        if events.count > 300 { events.removeFirst(events.count - 300) }

        if !(isEnumerating && message.command.key == "05:04") {
            mark(
                message.command.key,
                text: text,
                failed: !message.succeeded,
                errorCode: message.errorCode)
        }

        if message.command.key == "05:01", let text = message.payload?.stringValue {
            nameFromDevice = text
        }

        if message.command.key == "03:01", let value = message.payload?.intValue {
            let profile = DeviceProfiles.profile(forLocalName: nameFromDevice ?? "")
            let mode = profile.ancMode(for: value)?.title ?? "desconocido"
            mark(message.command.key, text: "\(value) · \(mode)", failed: false)
        }

        if message.command.key == "04:2A" {
            if case .array(let values)? = message.payload, values.count >= 2, message.succeeded {
                equalizerBands = values.count
            } else if message.errorCode == 1, toneControlResponds {
                equalizerBands = 2
            }
        }

        if message.succeeded,
            message.command.key == "04:18" || message.command.key == "04:1A" {
            toneControlResponds = true
            if equalizerBands == nil { equalizerBands = 2 }
        }
    }

    /// Un setter aceptado responde sin payload: eso es una confirmación, no un fallo.
    private func describe(_ message: BWRPCMessage) -> String {
        if message.succeeded, message.payload == nil,
            BWRPCCatalog.setters.contains(where: { $0.key == message.command.key }) {
            return "aplicado"
        }
        return message.valueDescription
    }

    private func isUnsupported(_ key: String) -> Bool {
        rows.first { $0.id == key }?.unsupported ?? false
    }

    /// Anota el resultado de un comando y lo resalta un instante.
    private func mark(_ key: String, text: String, failed: Bool, errorCode: UInt16? = nil) {
        guard let index = rows.firstIndex(where: { $0.id == key }) else { return }
        rows[index].text = errorCode == 1 ? "no soportado" : text
        rows[index].failed = failed
        if errorCode == 1 { rows[index].unsupported = true }
        rows[index].updatedAt = Date()
        rows[index].isFresh = true

        Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(900))
            guard let self, let index = self.rows.firstIndex(where: { $0.id == key })
            else { return }
            self.rows[index].isFresh = false
        }
    }
}
