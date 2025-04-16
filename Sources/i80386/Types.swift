protocol DataType: DigitsStringRepresentation {}

extension UInt8: DataType {} // PM, p. 24 ff.
extension UInt16: DataType {}
extension UInt32: DataType {}
extension UInt64: DataType {} // PM, p. 48

public typealias Byte = UInt8
public typealias Word = UInt16
public typealias DWord = UInt32
typealias QWord = UInt64

typealias Addr = DWord

extension Word {
    var lowOrderByte: Byte {
        get { Byte(self & 0x00FF) }
        set(byte) { self = (self & 0xFF00) + Word(byte) }
    }
    var highOrderByte: Byte {
        get { Byte((self & 0xFF00) >> 8) }
        set(byte) { self = (self & 0x00FF) + Word(byte) << 8 }
    }
}

extension DWord {
    var lowOrderWord: Word {
        get { Word(self & 0x0000FFFF) }
        set(word) { self = (self & 0xFFFF0000) + DWord(word) }
    }
    var highOrderWord: Word {
        get { Word((self & 0xFFFF0000) >> 16) }
        set(word) { self = (self & 0x0000FFFF) + DWord(word) << 16 }
    }
}

extension QWord {
    var lowOrderDWord: DWord {
        get { DWord(self & 0x00000000FFFFFFFF) }
        set(dword) { self = (self & 0xFFFFFFFF00000000) + QWord(dword) }
    }
    var highOrderDWord: DWord {
        get { DWord((self & 0xFFFFFFFF00000000) >> 32) }
        set(dword) { self = (self & 0x00000000FFFFFFFF) + QWord(dword) << 32 }
    }
}

// naming considerations:
// as... for instance conversion
// to... for conversions of external variable
// protocol considerations:
// `func` if default implementation optional
// `var` computed property if no default applicable
protocol DigitsStringRepresentation {
    func asBinDigits() -> String
    func asHexDigits() -> String
    static func toBinDigits(_ value: Self) -> String
    static func toHexDigits(_ value: Self) -> String
}

extension DigitsStringRepresentation where Self: BinaryInteger {
    func asBinDigits() -> String {
        Self.toBinDigits(self)
    }

    func asHexDigits() -> String {
        Self.toHexDigits(self)
    }

    static func toBinDigits(_ value: Self) -> String {
        Self.toAnyDigits(value, radix: 2)
    }

    static func toHexDigits(_ value: Self) -> String {
       Self.toAnyDigits(value, radix: 16)
    }

    static private func toAnyDigits(_ value: Self, radix: Int) -> String {
        var digits = ""
        for i in (0..<MemoryLayout<Self>.size).reversed() {
            digits += String(Int(value) >> i * 8, radix: 2, padToLength: 8)
        }
        return digits
    }
}
