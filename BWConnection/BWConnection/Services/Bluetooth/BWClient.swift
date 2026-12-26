import Foundation
import Observation

/// Canal de control del auricular: envía una petición y espera su respuesta.
@Observable
final class BWClient {
    let bluetooth = BluetoothService()

    /// Quien quiera enterarse de cada trama que llega. Puede haber varios.
    private var listeners: [(BWRPCMessage) -> Void] = []

    /// Una sola petición en vuelo. Las demás esperan su turno.
    private var busy = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    private var pending:
        (id: Int, key: String, continuation: CheckedContinuation<BWRPCMessage?, Never>)?
    private var nextID = 0
    private let timeout: Duration

    init(timeout: Duration = .milliseconds(2000)) {
        self.timeout = timeout
        bluetooth.onFrame = { [weak self] data in
            self?.receive(data)
        }
    }

    func observe(_ handler: @escaping (BWRPCMessage) -> Void) {
        listeners.append(handler)
    }

    func start() {
        bluetooth.start()
    }

    func connect(_ device: BluetoothService.Device) {
        bluetooth.connect(device)
    }

    /// Envía un comando y espera su respuesta. Devuelve `nil` si vence el plazo.
    func exchange(_ command: BWRPCCommand, payload: MessagePack.Value? = nil) async
        -> BWRPCMessage?
    {
        await acquire()
        defer { release() }

        nextID += 1
        let id = nextID
        let frame = BWRPC.request(command, payload: payload)

        return await withCheckedContinuation {
            (continuation: CheckedContinuation<BWRPCMessage?, Never>) in
            pending = (id, command.key, continuation)
            bluetooth.send(frame)

            Task { [weak self] in
                try? await Task.sleep(for: self?.timeout ?? .milliseconds(2000))
                self?.finish(id: id, message: nil)
            }
        }
    }

    private func acquire() async {
        if !busy {
            busy = true
            return
        }
        await withCheckedContinuation { waiting.append($0) }
    }

    private func release() {
        if let next = waiting.first {
            waiting.removeFirst()
            next.resume()
        } else {
            busy = false
        }
    }

    private func receive(_ data: Data) {
        guard let message = try? BWRPC.decode(data) else { return }

        for listener in listeners { listener(message) }

        if pending?.key == message.command.key {
            finish(id: nil, message: message)
        }
    }

    /// Solo resuelve la petición que sigue esperando: un plazo viejo no puede cerrar
    /// la petición siguiente.
    private func finish(id: Int?, message: BWRPCMessage?) {
        guard let pending else { return }
        if let id, pending.id != id { return }
        self.pending = nil
        pending.continuation.resume(returning: message)
    }

    /// Vacía la espera en curso, por ejemplo al desconectar.
    func cancelPending() {
        finish(id: nil, message: nil)
    }
}
