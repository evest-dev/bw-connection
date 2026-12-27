import AppKit
import IOBluetooth

/// Mantiene la aplicación viva en segundo plano mientras el enlace esté listo.
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Instancia viva del delegado; el panel la usa para pedir la salida.
    static weak var shared: AppDelegate?

    var session: AppSession?

    private var allowQuit = false
    private var isInBackground = false
    private var backgroundTimer: Timer?

    private var bluetooth: BluetoothService? { session?.client.bluetooth }

    override init() {
        super.init()
        AppDelegate.shared = self
    }

    /// Cierre pedido desde el panel: se salta la regla de segundo plano.
    func quitForReal() {
        allowQuit = true
        leaveBackground()
        NSApp.terminate(nil)
    }

    /// Cerrar la app con el enlace vivo la deja en segundo plano: sin icono en el Dock
    /// y vigilando que el enlace siga listo.
    private func enterBackground() {
        isInBackground = true
        NSApp.setActivationPolicy(.accessory)
        NSApp.hide(nil)
        backgroundTimer?.invalidate()
        backgroundTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) {
            [weak self] _ in
            guard let self else { return }
            // Si el enlace se pierde, la app se cierra de verdad.
            if self.bluetooth?.isReady != true {
                self.quitForReal()
            }
        }
    }

    /// Volver al primer plano y cancelar la vigilancia.
    private func leaveBackground() {
        backgroundTimer?.invalidate()
        backgroundTimer = nil
        if isInBackground {
            isInBackground = false
            NSApp.setActivationPolicy(.regular)
        }
    }

    /// Cerrar el enlace de audio del Mac con el auricular (Bluetooth clásico) sin
    /// desemparejarlo. El BLE de control se cierra aparte con `disconnect()`.
    private func disconnectAudioLink() {
        guard let device = audioLinkDevice(), device.isConnected() else { return }
        _ = device.closeConnection()
    }

    /// Dispositivo de Bluetooth clásico del auricular: por su MAC o, si aún no se
    /// conoce, por el nombre local.
    private func audioLinkDevice() -> IOBluetoothDevice? {
        if let mac = session?.device.macAddress,
            let device = IOBluetoothDevice(addressString: Self.address(mac))
        {
            return device
        }

        guard let name = session?.device.name, !name.isEmpty else { return nil }
        let paired = IOBluetoothDevice.pairedDevices()?.compactMap { $0 as? IOBluetoothDevice }
        return paired?.first { $0.name == name }
    }

    /// Dirección con dos puntos, tal como la espera IOBluetooth.
    private static func address(_ raw: String) -> String {
        let hex = raw.filter(\.isHexDigit).uppercased()
        guard hex.count == 12 else { return raw }

        var parts: [String] = []
        var index = hex.startIndex
        while index < hex.endIndex {
            let next = hex.index(index, offsetBy: 2)
            parts.append(String(hex[index..<next]))
            index = next
        }
        return parts.joined(separator: ":")
    }

    /// Con el enlace vivo, cerrar la app la deja en segundo plano; si no, se cierra.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let bluetooth, bluetooth.isReady else { return .terminateNow }
        if !allowQuit {
            enterBackground()
            return .terminateCancel
        }

        // Salida pedida desde el panel: se desconecta el enlace (sin desemparejar)
        // y se espera a que caiga antes de terminar.
        leaveBackground()
        bluetooth.disconnect()
        disconnectAudioLink()
        Task { @MainActor in
            for _ in 0..<20 {
                if !bluetooth.isReady { break }
                try? await Task.sleep(for: .milliseconds(50))
            }
            NSApplication.shared.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }
}
