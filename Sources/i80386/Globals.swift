// http://www.graphics.stanford.edu/~seander/bithacks.html#ParityParallel
func parityFlag(for value: QWord) -> DWord {
    var parity = DWord(truncatingIfNeeded: value ^ value >> 32)
    parity ^= parity >> 16
    parity ^= parity >> 8
    parity ^= parity >> 4
    parity &= 0xF
    return (0x6996 >> parity & 1) > 0 ? 0 : 4
}

func parityFlag(for value: DWord) -> DWord {
    var parity = value ^ value >> 16
    parity ^= parity >> 8
    parity ^= parity >> 4
    parity &= 0xF
    return (0x6996 >> parity & 1) > 0 ? 0 : 4
}

func parityFlag(for value: Word) -> DWord {
    var parity = DWord(value ^ value >> 8)
    parity ^= parity >> 4
    parity &= 0xF
    return (0x6996 >> parity & 1) > 0 ? 0 : 4
}

func parityFlag(for value: Byte) -> DWord {
    var parity = DWord(value ^ value >> 4)
    parity &= 0xF
    return (0x6996 >> parity & 1) > 0 ? 0 : 4
}
