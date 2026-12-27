import CoreAudio
import Foundation
import Observation

/// Listar las salidas del Mac, elegir la de por defecto y ajustar su volumen.
@Observable
final class AudioService {
    struct Output: Identifiable, Equatable {
        let id: AudioDeviceID
        let name: String
        let isBluetooth: Bool
    }

    private(set) var outputs: [Output] = []
    private(set) var defaultOutputID: AudioDeviceID = 0
    private(set) var volume: Float = 0
    private(set) var lastError: String?

    /// Impedir que la relectura cambie el volumen mientras se mueve a mano.
    var draftIgnore = false

    private typealias Listener =
        (object: AudioObjectID, address: AudioObjectPropertyAddress,
        block: AudioObjectPropertyListenerBlock)

    private var systemListeners: [Listener] = []
    private var volumeListeners: [Listener] = []
    private var refreshTask: Task<Void, Never>?
    private var knownNames: [AudioDeviceID: String] = [:]

    init() {
        refresh()
        observeSystem()
        observeVolume()
    }

    deinit {
        remove(systemListeners)
        remove(volumeListeners)
    }

    // MARK: - Avisos del sistema

    /// Registrar avisos de cambio de salida por defecto y de la lista de dispositivos.
    private func observeSystem() {
        listen(
            AudioObjectID(kAudioObjectSystemObject),
            Self.address(kAudioHardwarePropertyDefaultOutputDevice)
        ) { [weak self] in
            self?.scheduleRefresh()
        }

        listen(
            AudioObjectID(kAudioObjectSystemObject),
            Self.address(kAudioHardwarePropertyDevices)
        ) { [weak self] in
            self?.scheduleRefresh()
        }
    }

    /// Agrupar los avisos seguidos (al conectar o desconectar algo) y releer una sola vez.
    private func scheduleRefresh() {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard let self, !Task.isCancelled else { return }
            self.refresh()
            self.observeVolume()
        }
    }

    /// Escuchar el volumen de la salida activa y quitar antes los avisos de la anterior.
    private func observeVolume() {
        remove(volumeListeners)
        volumeListeners.removeAll()
        guard defaultOutputID != 0 else { return }

        let handler: () -> Void = { [weak self] in
            guard let self else { return }
            self.volume = self.readVolume()
        }

        listen(
            defaultOutputID,
            Self.address(kAudioDevicePropertyVolumeScalar, scope: kAudioObjectPropertyScopeOutput),
            handler, into: &volumeListeners)

        for channel: UInt32 in [1, 2] {
            listen(
                defaultOutputID,
                Self.address(
                    kAudioDevicePropertyVolumeScalar,
                    scope: kAudioObjectPropertyScopeOutput,
                    element: channel),
                handler,
                into: &volumeListeners)
        }
    }

    private func listen(
        _ object: AudioObjectID,
        _ address: AudioObjectPropertyAddress,
        _ handler: @escaping () -> Void,
        into storage: UnsafeMutablePointer<[Listener]>? = nil
    ) {
        var address = address
        let block: AudioObjectPropertyListenerBlock = { _, _ in
            DispatchQueue.main.async { handler() }
        }
        guard AudioObjectAddPropertyListenerBlock(object, &address, DispatchQueue.main, block) == noErr
        else { return }

        let listener: Listener = (object, address, block)
        if let storage {
            storage.pointee.append(listener)
        } else {
            systemListeners.append(listener)
        }
    }

    private func remove(_ listeners: [Listener]) {
        for listener in listeners {
            var address = listener.address
            AudioObjectRemovePropertyListenerBlock(
                listener.object, &address, DispatchQueue.main, listener.block)
        }
    }

    // MARK: - Lectura y escritura

    /// Leer de nuevo los dispositivos, la salida por defecto y su volumen.
    func refresh() {
        outputs = outputDevices()
        defaultOutputID = Self.defaultOutput()
        volume = readVolume()
    }

    /// Leer de nuevo solo el volumen de la salida activa.
    func refreshVolume() {
        guard !draftIgnore else { return }

        // Si la salida por defecto es otra, los datos anteriores ya no valen:
        // releer todo.
        if Self.defaultOutput() != defaultOutputID {
            refresh()
            return
        }

        volume = readVolume()
    }

    /// Cambiar la salida por defecto del sistema.
    func select(_ output: Output) {
        var device = output.id
        var address = Self.address(kAudioHardwarePropertyDefaultOutputDevice)

        let status = AudioObjectSetPropertyData(
            AudioObjectID(kAudioObjectSystemObject), &address, 0, nil,
            UInt32(MemoryLayout<AudioDeviceID>.size), &device)

        if status == noErr {
            lastError = nil
            defaultOutputID = output.id
            volume = readVolume()
        } else {
            lastError = "No se pudo cambiar la salida (\(status))"
        }
    }

    func setVolume(_ value: Float) {
        let clamped = min(1, max(0, value))
        volume = clamped

        if writeVolume(clamped, element: kAudioObjectPropertyElementMain) { return }
        // Si el dispositivo no tiene volumen maestro, escribir en los canales 1 y 2.
        _ = writeVolume(clamped, element: 1)
        _ = writeVolume(clamped, element: 2)
    }

    private func writeVolume(_ level: Float, element: AudioObjectPropertyElement) -> Bool {
        var address = Self.address(
            kAudioDevicePropertyVolumeScalar,
            scope: kAudioObjectPropertyScopeOutput,
            element: element)
        guard AudioObjectHasProperty(defaultOutputID, &address) else { return false }

        var value = level
        return AudioObjectSetPropertyData(
            defaultOutputID, &address, 0, nil,
            UInt32(MemoryLayout<Float>.size), &value) == noErr
    }

    private func readVolume() -> Float {
        if let value = readVolume(element: kAudioObjectPropertyElementMain) { return value }
        for element: AudioObjectPropertyElement in [1, 2] {
            if let value = readVolume(element: element) { return value }
        }
        // Si no se puede leer, conservar el último valor en vez de mostrar 0 %.
        return volume
    }

    private func readVolume(element: AudioObjectPropertyElement) -> Float? {
        var address = Self.address(
            kAudioDevicePropertyVolumeScalar,
            scope: kAudioObjectPropertyScopeOutput,
            element: element)
        guard AudioObjectHasProperty(defaultOutputID, &address) else { return nil }

        var value: Float = 0
        var size = UInt32(MemoryLayout<Float>.size)
        guard
            AudioObjectGetPropertyData(defaultOutputID, &address, 0, nil, &size, &value) == noErr
        else { return nil }
        return value
    }

    // MARK: - Dispositivos del sistema

    private func outputDevices() -> [Output] {
        var address = Self.address(kAudioHardwarePropertyDevices)
        var size: UInt32 = 0
        guard
            AudioObjectGetPropertyDataSize(
                AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size) == noErr
        else { return [] }

        let count = Int(size) / MemoryLayout<AudioDeviceID>.size
        var identifiers = [AudioDeviceID](repeating: 0, count: count)
        guard
            AudioObjectGetPropertyData(
                AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &identifiers)
                == noErr
        else { return [] }

        return identifiers.compactMap { identifier in
            guard Self.hasOutputStreams(identifier) else { return nil }
            return Output(
                id: identifier,
                name: name(of: identifier),
                isBluetooth: Self.transportType(of: identifier) == kAudioDeviceTransportTypeBluetooth
            )
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private static func defaultOutput() -> AudioDeviceID {
        var address = address(kAudioHardwarePropertyDefaultOutputDevice)
        var identifier: AudioDeviceID = 0
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        guard
            AudioObjectGetPropertyData(
                AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &identifier)
                == noErr
        else { return 0 }
        return identifier
    }

    private func name(of device: AudioDeviceID) -> String {
        if let known = knownNames[device] { return known }
        let value = Self.readName(of: device)
        knownNames[device] = value
        return value
    }

    private static func readName(of device: AudioDeviceID) -> String {
        var address = address(kAudioObjectPropertyName)
        guard AudioObjectHasProperty(device, &address) else {
            return "Dispositivo \(device)"
        }
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        var value: Unmanaged<CFString>?
        guard AudioObjectGetPropertyData(device, &address, 0, nil, &size, &value) == noErr,
            let value
        else { return "Dispositivo \(device)" }
        return value.takeRetainedValue() as String
    }

    private static func transportType(of device: AudioDeviceID) -> UInt32 {
        var address = address(kAudioDevicePropertyTransportType)
        guard AudioObjectHasProperty(device, &address) else { return 0 }
        var value: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectGetPropertyData(device, &address, 0, nil, &size, &value) == noErr
        else { return 0 }
        return value
    }

    private static func hasOutputStreams(_ device: AudioDeviceID) -> Bool {
        var address = address(
            kAudioDevicePropertyStreams, scope: kAudioObjectPropertyScopeOutput)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(device, &address, 0, nil, &size) == noErr else {
            return false
        }
        return size > 0
    }

    private static func address(
        _ selector: AudioObjectPropertySelector,
        scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal,
        element: AudioObjectPropertyElement = kAudioObjectPropertyElementMain
    ) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: element)
    }
}
