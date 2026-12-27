import Foundation
import Observation

/// Datos y acciones del auricular tal como los usa la interfaz.
@Observable
final class DeviceState {
    let client: BWClient
    var bluetooth: BluetoothService { client.bluetooth }

    private(set) var name: String?
    private(set) var battery: Int?
    private(set) var isCharging: Bool?
    private(set) var ambientMode: ANCMode?
    /// Agudos y graves en décimas de decibelio.
    private(set) var treble: Int?
    private(set) var bass: Int?
    private(set) var wearSensor: Bool?
    private(set) var wearSensitivity: Int?
    private(set) var standbyMinutes: Int?
    private(set) var quickAction: Bool?
    private(set) var equalizerBands: Int?
    private(set) var softwareVersion: String?
    private(set) var componentVersion: String?
    private(set) var serialNumber: String?
    private(set) var macAddress: String?
    private(set) var writeError: String?
    private(set) var pairedDevices: [PairedDevice] = []

    /// Ya se hizo la primera lectura completa: la interfaz puede mostrarse.
    private(set) var hasLoaded = false

    /// Perfil del modelo, deducido del nombre local.
    var profile: DeviceProfile { DeviceProfiles.profile(forLocalName: name ?? "") }

    init(client: BWClient) {
        self.client = client
        client.observe { [weak self] message in
            self?.apply(message)
        }
    }

    func start() {
        client.start()
    }

    func connect(_ device: BluetoothService.Device) {
        client.connect(device)
    }

    /// El enlace bt se desconectó: se borran los datos anteriores, y vuelve a leer conexión existente.
    func connectionLost() {
        name = nil
        battery = nil
        isCharging = nil
        ambientMode = nil
        treble = nil
        bass = nil
        wearSensor = nil
        wearSensitivity = nil
        standbyMinutes = nil
        quickAction = nil
        equalizerBands = nil
        softwareVersion = nil
        componentVersion = nil
        serialNumber = nil
        macAddress = nil
        writeError = nil
        pairedDevices = []
        hasLoaded = false
    }

    /// Lee todo lo que muestra la interfaz.
    func refresh() async {
        hasLoaded = false

        for command in Commands.reads {
            guard !Task.isCancelled else { return }
            _ = await client.exchange(command)
        }

        await readPairedDevices()
        guard !Task.isCancelled else { return }
        hasLoaded = true
    }

    // MARK: - Controles

    func setAmbient(_ mode: ANCMode) async {
        guard let value = profile.ancValue(for: mode) else { return }
        await write(Commands.setAmbient, payload: .int(value), readBack: Commands.ambient)
    }

    func setBass(_ tenths: Int) async {
        await write(Commands.setBass, payload: .int(tenths), readBack: Commands.bass)
    }

    func setTreble(_ tenths: Int) async {
        await write(Commands.setTreble, payload: .int(tenths), readBack: Commands.treble)
    }

    func setWearSensor(_ enabled: Bool) async {
        await write(Commands.setWear, payload: .bool(enabled), readBack: Commands.wear)
    }

    func setWearSensitivity(_ level: Int) async {
        await write(
            Commands.setWearSensitivity, payload: .int(min(3, max(1, level))),
            readBack: Commands.wearSensitivity)
    }

    func setStandby(minutes: Int) async {
        await write(Commands.setStandby, payload: .int(minutes), readBack: Commands.standby)
    }

    func setQuickAction(_ enabled: Bool) async {
        await write(
            Commands.setQuickAction, payload: .int(enabled ? 1 : 0), readBack: Commands.quickAction)
    }

    func rename(_ newName: String) async {
        writeError = nil
        guard let reply = await client.exchange(Commands.setName, payload: .string(newName)) else {
            writeError = "Renombrar: sin respuesta"
            return
        }
        guard reply.succeeded else {
            writeError = "Renombrar: error \(reply.errorCode)"
            return
        }
        writeError = nil
        // El auricular aplica el nombre con retraso: se relee un momento después.
        try? await Task.sleep(for: .milliseconds(300))
        _ = await client.exchange(Commands.name)
    }

    /// Envía un valor, comprueba que el auricular lo acepta y lo relee.
    private func write(_ set: BWRPCCommand, payload: MessagePack.Value, readBack: BWRPCCommand)
        async
    {
        writeError = nil
        guard let reply = await client.exchange(set, payload: payload) else {
            writeError = "\(set.name): sin respuesta"
            return
        }
        guard reply.succeeded else {
            writeError = "\(set.name): error \(reply.errorCode)"
            return
        }
        _ = await client.exchange(readBack)
    }

    // MARK: - Lectura de emparejados

    private func readPairedDevices() async {
        pairedDevices = []

        guard let reply = await client.exchange(Commands.pairedCount),
            let count = reply.payload?.intValue, count > 0
        else { return }

        for index in 0..<min(count, 8) {
            guard let message = await client.exchange(Commands.paired, payload: .int(index)),
                message.succeeded, let device = PairedDevice.parse(message.payload, index: index)
            else { continue }
            pairedDevices.append(device)
        }
    }

    // MARK: - Datos recibidos

    private func apply(_ message: BWRPCMessage) {
        guard message.succeeded else { return }

        switch message.command.key {
        case Commands.name.key:
            name = message.payload?.stringValue
        case Commands.battery.key:
            battery = message.payload?.intValue
        case Commands.charging.key:
            isCharging = message.payload?.boolValue
        case Commands.ambient.key:
            ambientMode = message.payload?.intValue.flatMap { profile.ancMode(for: $0) }
        case Commands.treble.key:
            treble = message.payload?.intValue
        case Commands.bass.key:
            bass = message.payload?.intValue
        case Commands.wear.key:
            wearSensor = message.payload?.boolValue
        case Commands.wearSensitivity.key:
            wearSensitivity = message.payload?.intValue
        case Commands.standby.key:
            standbyMinutes = message.payload?.intValue
        case Commands.quickAction.key:
            quickAction = message.payload?.boolValue
        case Commands.softwareVersion.key:
            softwareVersion = text(message.payload)
        case Commands.componentVersion.key:
            componentVersion = text(message.payload)
        case Commands.serialNumber.key:
            serialNumber = text(message.payload)
        case Commands.macAddress.key:
            macAddress = text(message.payload)
        case Commands.equalizer.key:
            if case .array(let values)? = message.payload, values.count >= 2 {
                equalizerBands = values.count
            }
        default:
            break
        }
    }

    private func text(_ payload: MessagePack.Value?) -> String? {
        payload?.stringValue ?? payload?.description
    }
}

/// Comandos que usa la interfaz. El resto del catálogo es de la pantalla de diagnóstico.
private enum Commands {
    static let name = command(0x05, 0x01, "Nombre local")
    static let battery = command(0x08, 0x0C, "Batería")
    static let charging = command(0x08, 0x0B, "Cargando")
    static let ambient = command(0x03, 0x01, "Control ambiental")
    static let treble = command(0x04, 0x1A, "Agudos")
    static let bass = command(0x04, 0x18, "Bass")
    static let wear = command(0x0A, 0x01, "Sensor de colocación")
    static let wearSensitivity = command(0x0A, 0x03, "Sensibilidad")
    static let standby = command(0x02, 0x06, "Espera automática")
    static let quickAction = command(0x08, 0x2B, "Acción rápida")
    static let equalizer = command(0x04, 0x2A, "EQ multibanda")
    static let softwareVersion = command(0x02, 0x01, "Versión de software")
    static let componentVersion = command(0x02, 0x02, "Versión de componente")
    static let serialNumber = command(0x08, 0x04, "Número de serie")
    static let macAddress = command(0x08, 0x02, "MAC")
    static let pairedCount = command(0x05, 0x0B, "Número de emparejados")
    static let paired = command(0x05, 0x04, "Dispositivo emparejado")

    static let setAmbient = command(0x03, 0x02, "Fijar control ambiental")
    static let setTreble = command(0x04, 0x19, "Fijar Agudos")
    static let setBass = command(0x04, 0x17, "Fijar Bass")
    static let setWear = command(0x0A, 0x02, "Fijar sensor de colocación")
    static let setWearSensitivity = command(0x0A, 0x04, "Fijar sensibilidad")
    static let setStandby = command(0x02, 0x05, "Fijar espera automática")
    static let setQuickAction = command(0x08, 0x2A, "Fijar acción rápida")
    static let setName = command(0x05, 0x02, "Fijar nombre local")

    static let reads: [BWRPCCommand] = [
        name, battery, charging, ambient, treble, bass,
        wear, wearSensitivity, standby, quickAction, equalizer,
        softwareVersion, componentVersion, serialNumber, macAddress,
    ]

    private static func command(_ namespace: UInt8, _ id: UInt8, _ name: String) -> BWRPCCommand {
        BWRPCCommand(namespace: namespace, commandID: id, name: name)
    }
}
