import Foundation

// MARK: - Comando

struct BWRPCCommand: Hashable, Identifiable {
    let namespace: UInt8
    let commandID: UInt8
    let name: String

    var id: String { key }
    var key: String { String(format: "%02X:%02X", namespace, commandID) }
}

// MARK: - Mensaje recibido

struct BWRPCMessage {
    enum Kind {
        case response
        case notification
    }

    let kind: Kind
    let command: BWRPCCommand
    let errorCode: UInt16
    let payload: MessagePack.Value?
    let decodeError: String?
    let raw: Data

    var succeeded: Bool { errorCode == 0 }

    var valueDescription: String {
        guard succeeded else { return "error \(errorCode)" }
        if let payload { return payload.description }
        if let decodeError { return "no decodificado: \(decodeError)" }
        return rawPayload.isEmpty ? "sin payload" : "raw " + rawPayload.hex
    }

    /// Bytes que siguen a la cabecera de una respuesta. Sirve para ver lo que no
    /// se pudo decodificar.
    private var rawPayload: Data {
        guard raw.count > 8 else { return Data() }
        return raw.subdata(in: 8..<raw.count)
    }
}

enum BWRPCError: Error, CustomStringConvertible {
    case tooShort
    case unsupportedType(UInt16)
    case badPayloadLength

    var description: String {
        switch self {
        case .tooShort: "trama demasiado corta"
        case .unsupportedType(let type): String(format: "tipo no soportado 0x%04X", type)
        case .badPayloadLength: "longitud del payload inválida"
        }
    }
}

// MARK: - Protocolo

enum BWRPC {
    static let requestUUID = "ada50ce9-67b8-4a97-9d8e-37e1d083156c"
    static let responseUUID = "cb909093-3559-4b0c-9a7f-3f1773122fdc"
    static let notificationUUID = "df55d475-9a32-457a-9e20-38cf14e853fb"

    static func request(_ command: BWRPCCommand, payload: MessagePack.Value? = nil) -> Data {
        let payloadData = MessagePack.encode(payload)
        let hasPayload = !payloadData.isEmpty
        let size = hasPayload ? payloadData.count + 6 : 4

        var data = Data([UInt8(size), 0x0B, hasPayload ? 0x92 : 0x12, command.commandID, command.namespace])
        if hasPayload {
            data.append(UInt8(payloadData.count & 0xFF))
            data.append(UInt8((payloadData.count >> 8) & 0xFF))
            data.append(payloadData)
        }
        return data
    }

    static func decode(_ data: Data) throws -> BWRPCMessage {
        let bytes = Array(data)
        guard bytes.count >= 4 else { throw BWRPCError.tooShort }

        let type = UInt16(bytes[0]) | (UInt16(bytes[1]) << 8)
        let command = BWRPCCommand(
            namespace: bytes[3],
            commandID: bytes[2],
            name: BWRPCCatalog.name(namespace: bytes[3], id: bytes[2])
        )

        switch type {
        case 0x120C, 0x920C:
            guard bytes.count >= 6 else { throw BWRPCError.tooShort }
            let error = UInt16(bytes[4]) | (UInt16(bytes[5]) << 8)
            var payload: MessagePack.Value?
            var decodeError: String?
            if type == 0x920C {
                guard bytes.count >= 8 else { throw BWRPCError.tooShort }
                let length = Int(bytes[6]) | (Int(bytes[7]) << 8)
                guard 8 + length <= bytes.count else { throw BWRPCError.badPayloadLength }
                do {
                    payload = try MessagePack.decode(bytes[8..<(8 + length)])
                } catch {
                    decodeError = String(describing: error)
                }
            }
            return BWRPCMessage(
                kind: .response, command: command, errorCode: error,
                payload: payload, decodeError: decodeError, raw: data)

        case 0x120D, 0x920D:
            var payload: MessagePack.Value?
            if type == 0x920D {
                guard bytes.count >= 6 else { throw BWRPCError.tooShort }
                let length = Int(bytes[4]) | (Int(bytes[5]) << 8)
                guard 6 + length <= bytes.count else { throw BWRPCError.badPayloadLength }
                payload = try? MessagePack.decode(bytes[6..<(6 + length)])
            }
            return BWRPCMessage(
                kind: .notification, command: command, errorCode: 0,
                payload: payload, decodeError: nil, raw: data)

        default:
            throw BWRPCError.unsupportedType(type)
        }
    }
}

// MARK: - Catálogo

enum BWRPCCatalog {
    static let all: [BWRPCCommand] = [
        cmd(0x08, 0x0C, "Batería"),
        cmd(0x08, 0x0B, "Cargando"),
        cmd(0x03, 0x01, "Control ambiental"),
        cmd(0x04, 0x18, "Bass"),
        cmd(0x04, 0x1A, "Agudos"),
        cmd(0x04, 0x2A, "EQ multibanda"),
        cmd(0x04, 0x2C, "Bypass del EQ"),
        cmd(0x0A, 0x01, "Sensor de colocación"),
        cmd(0x0A, 0x03, "Sensibilidad"),
        cmd(0x02, 0x06, "Espera automática"),
        cmd(0x08, 0x2B, "Acción rápida"),
        cmd(0x05, 0x01, "Nombre local"),
        cmd(0x05, 0x04, "Dispositivo emparejado"),
        cmd(0x05, 0x0B, "Número de emparejados"),
        cmd(0x04, 0x0C, "Fuente de audio"),
        cmd(0x05, 0x06, "Códec"),
        cmd(0x04, 0x14, "Frecuencia de muestreo"),
        cmd(0x02, 0x01, "Versión de software"),
        cmd(0x02, 0x02, "Versión de componente"),
        cmd(0x08, 0x04, "Número de serie"),
        cmd(0x08, 0x02, "MAC"),
        cmd(0x04, 0x09, "Avisos de voz"),
        cmd(0x04, 0x2E, "Audio espacial"),
        cmd(0x04, 0x30, "Preset espacial"),
        cmd(0x02, 0x07, "Estado del dispositivo"),
        cmd(0x02, 0x0B, "Modo actual"),
        cmd(0x05, 0x11, "Modo emparejamiento"),
        cmd(0x08, 0x06, "Info de batería"),
        cmd(0x08, 0x0A, "Temperatura de batería"),
        cmd(0x08, 0x11, "Corriente"),
        cmd(0x08, 0x12, "Voltaje"),
        cmd(0x08, 0x23, "Tiempo hasta vaciarse"),
        cmd(0x08, 0x24, "Tiempo hasta carga completa"),
        cmd(0x08, 0x25, "Ciclos de batería"),
        cmd(0x08, 0x26, "Edad de la batería"),
        cmd(0x08, 0x32, "Contador de reinicio aprendido"),
    ]

    /// Comandos de escritura. No se leen
    static let setters: [BWRPCCommand] = [
        cmd(0x03, 0x02, "Fijar control ambiental"),
        cmd(0x04, 0x17, "Fijar Bass"),
        cmd(0x04, 0x19, "Fijar Agudos"),
        cmd(0x04, 0x29, "Fijar EQ multibanda"),
        cmd(0x04, 0x2B, "Fijar bypass del EQ"),
        cmd(0x04, 0x2D, "Fijar audio espacial"),
        cmd(0x04, 0x2F, "Fijar preset espacial"),
        cmd(0x04, 0x08, "Fijar avisos de voz"),
        cmd(0x0A, 0x02, "Fijar sensor de colocación"),
        cmd(0x0A, 0x04, "Fijar sensibilidad"),
        cmd(0x02, 0x05, "Fijar espera automática"),
        cmd(0x08, 0x2A, "Fijar acción rápida"),
        cmd(0x05, 0x02, "Fijar nombre local"),
    ]

    static func name(namespace: UInt8, id: UInt8) -> String {
        (all + setters).first { $0.namespace == namespace && $0.commandID == id }?.name
            ?? String(format: "Desconocido %02X:%02X", namespace, id)
    }

    private static func cmd(_ namespace: UInt8, _ id: UInt8, _ name: String) -> BWRPCCommand {
        BWRPCCommand(namespace: namespace, commandID: id, name: name)
    }
}
