// PM, p. 24 ff.
public typealias Byte = UInt8
public typealias Word = UInt16
public typealias DWord = UInt32
// PM, p. 48
typealias QWord = UInt64

// PM, p. 35
typealias OAddr = DWord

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
// `func` if default optional
// `var` if default n/ a
extension BinaryInteger {
    func asBinDigits() -> String {
        Self.toBinDigits(self)
    }

    func asHexDigits() -> String {
        Self.toHexDigits(self)
    }

    static func toBinDigits(_ value: Self) -> String {
        Self.toAnyDigits(value, 2, true)
    }

    static func toHexDigits(_ value: Self) -> String {
       Self.toAnyDigits(value, 16)
    }

    static private func toAnyDigits(_ value: Self, _ radix: Int, _ separator: Bool = false) -> String {
        var string = ""
        for digit in (0..<MemoryLayout<Self>.size).reversed() {
            let byte = Int(value >> (digit * 8) & 0xFF)
            string += String(byte, radix: radix, padToLength: 8)
            if separator && digit > 0 { string += "." }
        }
        return string
    }
}
