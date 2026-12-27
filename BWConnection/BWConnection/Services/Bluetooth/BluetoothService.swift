import AppKit
import CoreBluetooth
import Foundation
import Observation

/// Enlace BLE con el auricular. Solo transporta bytes: no conoce el protocolo.
@Observable
final class BluetoothService: NSObject {
    enum State: Equatable {
        case idle
        case unauthorized
        case poweredOff
        case scanning
        case connecting
        case discovering
        case ready
        case failed(String)
    }

    struct Device: Identifiable {
        let id: UUID
        let name: String
        let rssi: Int
        fileprivate let peripheral: CBPeripheral
    }

    private(set) var state: State = .idle
    private(set) var devices: [Device] = []
    private(set) var serviceUUIDs: [String] = []

    /// Se llama con cada trama que llega del auricular.
    var onFrame: ((Data) -> Void)?

    /// El Mac tiene un auricular como salida de audio. Lo mantiene al día el audio.
    var audioRoutePresent = false {
        didSet {
            guard audioRoutePresent, !oldValue, case .failed = state else { return }
            beginScanning()
        }
    }

    var isReady: Bool { state == .ready }

    private var central: CBCentralManager?
    private var peripheral: CBPeripheral?
    private var requestCharacteristic: CBCharacteristic?
    private var responseCharacteristic: CBCharacteristic?
    /// Solo se publica `ready` cuando la característica de respuestas notifica.
    private var responseNotifying = false
    private var scanTimeout: Task<Void, Never>?
    private var connectTimeout: Task<Void, Never>?
    private var retryTask: Task<Void, Never>?
    private var wakeObserver: NSObjectProtocol?

    // MARK: - Arranque

    func start() {
        guard central == nil else {
            refreshScanning()
            return
        }

        let manager = CBCentralManager(delegate: self, queue: .main)
        central = manager

        // Al despertar el Mac el enlace puede caerse sin aviso: se retoma la búsqueda.
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            guard let self, self.central != nil, !self.isReady else { return }
            self.beginScanning()
        }

        // Con el estado todavía desconocido se espera al delegado.
        if manager.state != .unknown { handleState(manager.state) }
    }

    private func handleState(_ bluetoothState: CBManagerState) {
        guard central != nil else { return }

        switch bluetoothState {
        case .poweredOn:
            beginScanning()
        case .unauthorized:
            state = .unauthorized
        case .poweredOff:
            state = .poweredOff
        case .unsupported:
            state = .failed("Bluetooth no disponible en este Mac")
        case .unknown, .resetting:
            Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(300))
                guard let self, let central = self.central else { return }
                self.handleState(central.state)
            }
        @unknown default:
            state = .idle
        }
    }

    // MARK: - Escaneo

    /// Empieza a escanear. Si en diez segundos no aparece nada, lo dice y vuelve a probar.
    func beginScanning() {
        // Con una conexión en marcha no se empieza a escanear: se dejaría a medias.
        switch state {
        case .connecting, .discovering, .ready: return
        default: break
        }

        scanTimeout?.cancel()
        retryTask?.cancel()
        state = .scanning
        central?.scanForPeripherals(withServices: nil)

        scanTimeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, let self, self.state == .scanning else { return }

            // Con el auricular presente en el Mac, el anuncio puede estar ocupado por
            // otro equipo: se vuelve a escanear en lugar de rendirse.
            if self.audioRoutePresent {
                self.beginScanning()
                return
            }

            self.central?.stopScan()
            self.state = .failed("No se encontró el auricular")
            self.scheduleRetry()
        }
    }

    /// Vuelve a buscar pasados unos segundos: el auricular puede encenderse después.
    private func scheduleRetry() {
        retryTask?.cancel()
        retryTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard let self, !Task.isCancelled else { return }
            if case .failed = self.state { self.beginScanning() }
        }
    }

    // MARK: - Conexión

    func connect(_ device: Device) {
        guard let central else { return }
        scanTimeout?.cancel()
        retryTask?.cancel()
        central.stopScan()

        state = .connecting
        responseNotifying = false
        peripheral = device.peripheral
        device.peripheral.delegate = self
        central.connect(device.peripheral)

        connectTimeout?.cancel()
        connectTimeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, let self, self.state == .connecting else { return }
            central.cancelPeripheralConnection(device.peripheral)
            self.state = .failed("El auricular no aceptó la conexión")
        }
    }

    func disconnect() {
        guard let central, let peripheral else { return }
        central.cancelPeripheralConnection(peripheral)
    }

    func send(_ frame: Data) {
        guard let peripheral, let requestCharacteristic else { return }
        let type: CBCharacteristicWriteType =
            requestCharacteristic.properties.contains(.write) ? .withResponse : .withoutResponse
        peripheral.writeValue(frame, for: requestCharacteristic, type: type)
    }

    private func refreshScanning() {
        switch state {
        case .idle, .failed:
            central?.scanForPeripherals(withServices: nil)
            state = .scanning
        default:
            break
        }
    }

    /// El canal está listo cuando existen las dos características y las respuestas notifican.
    private func publishIfReady() {
        guard requestCharacteristic != nil, responseCharacteristic != nil, responseNotifying else {
            return
        }
        state = .ready
    }
}

// MARK: - CBCentralManagerDelegate

extension BluetoothService: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        handleState(central.state)
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let name =
            peripheral.name
            ?? (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
            ?? ""

        guard !name.isEmpty else { return }

        // Si aparece un auricular de la familia y no hay conexión, se conecta solo.
        if state == .scanning, DeviceProfiles.isHeadphone(name) {
            connect(
                Device(
                    id: peripheral.identifier, name: name, rssi: RSSI.intValue,
                    peripheral: peripheral))
            return
        }

        let found = Device(
            id: peripheral.identifier, name: name, rssi: RSSI.intValue, peripheral: peripheral)
        if let index = devices.firstIndex(where: { $0.id == peripheral.identifier }) {
            devices[index] = found
        } else {
            devices.append(found)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        guard peripheral == self.peripheral else { return }
        connectTimeout?.cancel()
        state = .discovering
        peripheral.discoverServices(nil)
    }

    func centralManager(
        _ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?
    ) {
        guard peripheral == self.peripheral else { return }
        connectTimeout?.cancel()
        state = .failed(error?.localizedDescription ?? "No se pudo conectar con el auricular")
    }

    func centralManager(
        _ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?
    ) {
        guard peripheral == self.peripheral else { return }
        requestCharacteristic = nil
        responseCharacteristic = nil
        responseNotifying = false
        self.peripheral = nil
        state = .idle

        // Se cayó la conexión: se vuelve a buscar en un momento.
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(1))
            guard let self, self.state == .idle else { return }
            self.beginScanning()
        }
    }
}

// MARK: - CBPeripheralDelegate

extension BluetoothService: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard error == nil else {
            state = .failed(error?.localizedDescription ?? "Error al descubrir servicios")
            return
        }

        serviceUUIDs = (peripheral.services ?? []).map { $0.uuid.uuidString.lowercased() }

        for service in peripheral.services ?? [] {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didDiscoverCharacteristicsFor service: CBService,
        error: Error?
    ) {
        for characteristic in service.characteristics ?? [] {
            switch characteristic.uuid.uuidString.lowercased() {
            case BWRPC.requestUUID:
                requestCharacteristic = characteristic
            case BWRPC.responseUUID:
                responseCharacteristic = characteristic
                peripheral.setNotifyValue(true, for: characteristic)
            case BWRPC.notificationUUID:
                peripheral.setNotifyValue(true, for: characteristic)
            default:
                break
            }
        }

        publishIfReady()
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateNotificationStateFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard error == nil, characteristic.isNotifying,
            characteristic.uuid.uuidString.lowercased() == BWRPC.responseUUID
        else { return }

        responseNotifying = true
        publishIfReady()
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard error == nil, let data = characteristic.value else { return }
        onFrame?(data)
    }
}
