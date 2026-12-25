import Foundation

/// Subconjunto de MessagePack: los tipos que usa el protocolo del auricular.
enum MessagePack {
    enum Value: CustomStringConvertible {
        case null
        case bool(Bool)
        case int(Int)
        case double(Double)
        case string(String)
        case binary(Data)
        case array([Value])
        case map([(Value, Value)])

        var description: String {
            switch self {
            case .null: "null"
            case .bool(let value): value ? "true" : "false"
            case .int(let value): String(value)
            case .double(let value): String(value)
            case .string(let value): value
            case .binary(let data): data.map { String(format: "%02X", $0) }.joined()
            case .array(let values): "[" + values.map(\.description).joined(separator: ", ") + "]"
            case .map(let pairs):
                "{" + pairs.map { "\($0.0.description): \($0.1.description)" }.joined(separator: ", ") + "}"
            }
        }

        var intValue: Int? {
            switch self {
            case .int(let value): value
            case .double(let value): Int(value)
            default: nil
            }
        }

        var boolValue: Bool? {
            switch self {
            case .bool(let value): value
            case .int(let value): value != 0
            default: nil
            }
        }

        var stringValue: String? {
            switch self {
            case .string(let value): value
            default: nil
            }
        }
    }

    enum PackError: Error, CustomStringConvertible {
        case unsupported(UInt8)
        case truncated
        case tooDeep

        var description: String {
            switch self {
            case .unsupported(let marker): String(format: "marcador 0x%02X", marker)
            case .truncated: "datos incompletos"
            case .tooDeep: "estructura demasiado anidada"
            }
        }
    }

    // MARK: Codificar

    static func encode(_ value: Value?) -> Data {
        guard let value else { return Data() }
        var output = Data()
        append(value, to: &output)
        return output
    }

    private static func append(_ value: Value, to output: inout Data) {
        switch value {
        case .null:
            output.append(0xC0)
        case .bool(let flag):
            output.append(flag ? 0xC3 : 0xC2)
        case .int(let number):
            appendInt(number, to: &output)
        case .string(let text):
            let bytes = Array(text.utf8)
            if bytes.count < 32 {
                output.append(0xA0 | UInt8(bytes.count))
            } else {
                output.append(0xD9)
                output.append(UInt8(bytes.count & 0xFF))
            }
            output.append(contentsOf: bytes)
        case .array(let values):
            if values.count < 16 {
                output.append(0x90 | UInt8(values.count))
            } else {
                output.append(0xDC)
                output.append(UInt8((values.count >> 8) & 0xFF))
                output.append(UInt8(values.count & 0xFF))
            }
            for item in values { append(item, to: &output) }
        case .double, .binary, .map:
            // Al dispositivo solo le enviamos enteros, booleanos, textos y arrays.
            break
        }
    }

    private static func appendInt(_ number: Int, to output: inout Data) {
        switch number {
        case 0...127:
            output.append(UInt8(number))
        case -32 ... -1:
            output.append(UInt8(bitPattern: Int8(number)))
        case -128...127:
            output.append(0xD0)
            output.append(UInt8(bitPattern: Int8(number)))
        case -32768...32767:
            output.append(0xD1)
            output.append(UInt8((number >> 8) & 0xFF))
            output.append(UInt8(number & 0xFF))
        case -2147483648...2147483647:
            output.append(0xD2)
            for shift in stride(from: 24, through: 0, by: -8) {
                output.append(UInt8((number >> shift) & 0xFF))
            }
        default:
            output.append(0xD3)
            for shift in stride(from: 56, through: 0, by: -8) {
                output.append(UInt8((number >> shift) & 0xFF))
            }
        }
    }

    // MARK: Decodificar

    static func decode(_ data: Data) throws -> Value {
        try decode(ArraySlice(data))
    }

    static func decode(_ slice: ArraySlice<UInt8>) throws -> Value {
        var reader = Reader(bytes: Array(slice))
        return try reader.read(depth: 0)
    }

    private struct Reader {
        let bytes: [UInt8]
        var index = 0

        mutating func read(depth: Int) throws -> Value {
            guard depth < 12 else { throw PackError.tooDeep }
            guard index < bytes.count else { throw PackError.truncated }
            let marker = bytes[index]
            index += 1

            switch marker {
            case 0x00...0x7F:
                return .int(Int(marker))
            case 0xE0...0xFF:
                return .int(Int(Int8(bitPattern: marker)))
            case 0xC0: return .null
            case 0xC2: return .bool(false)
            case 0xC3: return .bool(true)
            case 0xA0...0xBF:
                return try readString(count: Int(marker & 0x1F))
            case 0xD9:
                return try readString(count: Int(try byte()))
            case 0xDA:
                return try readString(count: Int(try uint16()))
            case 0xDB:
                return try readString(count: Int(try uint32()))
            case 0x80...0x8F:
                return try readMap(count: Int(marker & 0x0F), depth: depth)
            case 0x90...0x9F:
                return try readArray(count: Int(marker & 0x0F), depth: depth)
            case 0xDC:
                return try readArray(count: Int(try uint16()), depth: depth)
            case 0xDD:
                return try readArray(count: Int(try uint32()), depth: depth)
            case 0xDE:
                return try readMap(count: Int(try uint16()), depth: depth)
            case 0xDF:
                return try readMap(count: Int(try uint32()), depth: depth)
            case 0xC4:
                return .binary(Data(try take(Int(try byte()))))
            case 0xC5:
                return .binary(Data(try take(Int(try uint16()))))
            case 0xCA:
                return .double(Double(Float(bitPattern: try uint32())))
            case 0xCB:
                return .double(Double(bitPattern: try uint64()))
            case 0xCC: return .int(Int(try byte()))
            case 0xCD: return .int(Int(try uint16()))
            case 0xCE: return .int(Int(try uint32()))
            case 0xCF: return .int(Int(try uint64()))
            case 0xD0: return .int(Int(Int8(bitPattern: try byte())))
            case 0xD1: return .int(Int(Int16(bitPattern: try uint16())))
            case 0xD2: return .int(Int(Int32(bitPattern: try uint32())))
            case 0xD3: return .int(Int(Int64(bitPattern: try uint64())))
            default: throw PackError.unsupported(marker)
            }
        }

        private mutating func readString(count: Int) throws -> Value {
            .string(String(decoding: try take(count), as: UTF8.self))
        }

        private mutating func readArray(count: Int, depth: Int) throws -> Value {
            var values: [Value] = []
            values.reserveCapacity(count)
            for _ in 0..<count { values.append(try read(depth: depth + 1)) }
            return .array(values)
        }

        private mutating func readMap(count: Int, depth: Int) throws -> Value {
            var pairs: [(Value, Value)] = []
            for _ in 0..<count {
                let key = try read(depth: depth + 1)
                pairs.append((key, try read(depth: depth + 1)))
            }
            return .map(pairs)
        }

        private mutating func take(_ count: Int) throws -> [UInt8] {
            guard count >= 0, index + count <= bytes.count else { throw PackError.truncated }
            let slice = Array(bytes[index..<(index + count)])
            index += count
            return slice
        }

        private mutating func byte() throws -> UInt8 {
            guard index < bytes.count else { throw PackError.truncated }
            defer { index += 1 }
            return bytes[index]
        }

        private mutating func uint16() throws -> UInt16 {
            let raw = try take(2)
            return UInt16(raw[0]) << 8 | UInt16(raw[1])
        }

        private mutating func uint32() throws -> UInt32 {
            let raw = try take(4)
            return raw.reduce(0) { $0 << 8 | UInt32($1) }
        }

        private mutating func uint64() throws -> UInt64 {
            let raw = try take(8)
            return raw.reduce(0) { $0 << 8 | UInt64($1) }
        }
    }
}


extension Data {
    var hex: String {
        map { String(format: "%02X", $0) }.joined(separator: " ")
    }
}
