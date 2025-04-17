extension BinaryInteger {
    func bits(at: Int, count: Int) -> Self {
        (at % MemoryLayout<Self>.size * 8) >> at & 1 << (count % MemoryLayout<Self>.size * 8) - 1
    }
}

extension BinaryInteger {
    // `as' for instance conversions ...
    func asBitString() -> String {
        Self.toBitString(self)
    }

    // ... `to' for external variables
    func asHexString() -> String {
        Self.toHexString(self)
    }

    static func toBitString(_ value: Self) -> String {
        Self.toAnyString(value, 2, true)
    }

    static func toHexString(_ value: Self) -> String {
       Self.toAnyString(value, 16)
    }

    static private func toAnyString(_ value: Self, _ radix: Int, _ separator: Bool = false) -> String {
        var string = ""
        for digit in (0..<MemoryLayout<Self>.size).reversed() {
            let byte = Int(value >> (digit * 8) & 0xFF)
            string += String(byte, radix: radix, padToLength: 8)
            if separator && digit > 0 { string += "." }
        }
        return string
    }
}
