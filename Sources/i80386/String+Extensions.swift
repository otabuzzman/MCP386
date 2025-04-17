extension String {
    public init(_ value: Int, radix: Int, padToLength: Int = 0) {
        assert(radix == 2 || radix == 8 || radix == 10 || radix == 16, "radix must be 2, 8, 10 or 16")
        let radixDigitsMap = [
            2: 64,
            8: 22,
            10: 20,
            16: 8
        ]
        // global max function covered by String.max
        let max: (Int, Int) -> Int = { a, b in a > b ? a : b }
        let number = String(value, radix: radix, uppercase: true)
        let zeroes: Int
        switch padToLength {
        case 0: // no padding
            zeroes = padToLength
        case -1: // pad to maximum digits count
            let digits = radixDigitsMap[radix]!
            zeroes = max(digits - number.count, 0)
        default: // pad to given digits count
            let digits = padToLength
            zeroes = max(digits - number.count, 0)
        }
        self = String(repeating: "0", count: zeroes) + number
    }
}
