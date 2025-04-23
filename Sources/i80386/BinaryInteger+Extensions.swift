extension BinaryInteger {
    func getBits(at: Int, count: Int) -> Self {
        let position = at % (MemoryLayout<Self>.size * 8)
        let mask: Self = 1 << (count % (MemoryLayout<Self>.size * 8)) - 1
        return self >> position & mask
    }

    mutating func setBits(at: Int, to: Self, count: Int) {
        let position = at % (MemoryLayout<Self>.size * 8)
        let mask: Self = 1 << (count % (MemoryLayout<Self>.size * 8)) - 1
        self = self & ~(mask << position) | to << position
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
        let digits = radix == 2 ? 8 : 2
        var string = ""
        for digit in (0..<MemoryLayout<Self>.size).reversed() {
            let byte = Int(value >> (digit * 8) & 0xFF)
            string += String(byte, radix: radix, padToLength: digits)
            if separator && digit > 0 { string += "." }
        }
        return string
    }
}
