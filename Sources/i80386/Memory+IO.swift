public class IOPortBank<A: GeneralAddress, P: IOPort>: MemoryBank {
    private var mapping: [A: P] = [:]
    
    public subscript(addr: A) -> P.IOData {
        get {
            guard let port = mapping[addr & A(A.bankOffsetMask)] else { return .zero }
            return port.rd()
        }
        set(iodata) {
            guard let port = mapping[addr & A(A.bankOffsetMask)] else { return }
            port.wr(iodata)
        }
    }
    
    func register(port: P, at addr: A) {
        mapping.updateValue(port, forKey: addr)
    }
}

public protocol IOPort {
    associatedtype IOData: UnsignedInteger
    func rd() -> IOData
    func wr(_ iodata: IOData)
}

public class Memory<B: MemoryBank> {
    private var slot: [B]
    
    init(defaultBank: B = DefaultBank<B.Address>()) {
        slot = [B](repeating: defaultBank, count: 1024 * 1024)
    }
    
    subscript(addr: B.Address) -> B.Element {
        get {
            let index = Int(addr >> B.Address.bankIndexShift)
            let offset = Int(addr) & B.Address.bankOffsetMask
            return slot[index][B.Address(offset)]
        }
        set(byte) {
            let index = Int(addr >> B.Address.bankIndexShift)
            let offset = Int(addr) & B.Address.bankOffsetMask
            slot[index][B.Address(offset)] = byte
        }
    }
    
    func register(bank: B, at addr: B.Address) {
        let index = Int(addr >> B.Address.bankIndexShift)
        slot[index] = bank
    }
}

public protocol MemoryBank {
    associatedtype Address: GeneralAddress
    associatedtype Element: UnsignedInteger
    // read/ write byte at bank-local address
    subscript(addr: Address) -> Element { get set }
}

public class DefaultBank<A: GeneralAddress>: MemoryBank {
    public subscript(addr: A) -> Byte {
        get { .zero }
        set(byte) {}
    }
}

public class RAMBank<A: GeneralAddress>: MemoryBank {
    private var bank: [Byte]
    
    init(fill: Byte = .zero) {
        bank = [Byte](repeating: fill, count: A.bankSize)
    }
    
    public subscript(addr: A) -> Byte {
        get { bank[Int(addr) & A.bankOffsetMask] }
        set(byte) { bank[Int(addr) & A.bankOffsetMask] = byte }
    }
}

public class ROMBank<A: GeneralAddress>: MemoryBank {
    private var bank: [Byte]
    
    init(bytes: [Byte]) {
        let count = min(bytes.count, A.bankSize)
        bank = [Byte](repeating: .zero, count: A.bankSize)
        bank.replaceSubrange(0..<count, with: bytes.prefix(count))
    }
    
    public subscript(addr: A) -> Byte {
        get { bank[Int(addr) & A.bankOffsetMask] }
        set(byte) {}
    }
}

public protocol GeneralAddress: UnsignedInteger {
    static var bankSize: Int { get }
    static var bankOffsetMask: Int { get }
    static var bankIndexShift: Int { get }
}

extension UInt32: GeneralAddress {
    public static var bankSize: Int { 0x01000 } // 4 kB
    public static var bankIndexShift: Int { 12 }
    public static var bankOffsetMask: Int { 0x00fff }
}

extension UInt64: GeneralAddress {
    public static var bankSize: Int { 0x20000 } // 128 kB
    public static var bankIndexShift: Int { 17 }
    public static var bankOffsetMask: Int { 0x1ffff }
}
