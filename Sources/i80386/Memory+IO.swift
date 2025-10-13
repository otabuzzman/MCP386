public class IOPortBank<A: GeneralAddress, P: IOPort>: IsolatedIO<A, P>, MemoryBank where P.Element == Byte {
    public override subscript(addr: A) -> P.Element {
        get {
             P.Element(super[addr & A(A.bankOffsetMask)])
        }
        set(iodata) {
             super[addr & A(A.bankOffsetMask)] = P.Element(iodata)
        }
    }
}

public class IsolatedIO<A: GeneralAddress, P: IOPort> {
    var mapping: [A: P] = [:]
    
    public subscript(addr: A) -> P.Element {
        get {
            guard let port = mapping[addr] else { return .zero }
            return port.rd()
        }
        set(iodata) {
            guard let port = mapping[addr] else { return }
            port.wr(iodata)
        }
    }
    
    public func register(port: P, at addr: A) {
        mapping.updateValue(port, forKey: addr)
    }
}

public protocol IOPort {
    associatedtype Element: UnsignedInteger
    func rd() -> Element
    func wr(_ iodata: Element)
}

public class Memory<A: GeneralAddress, B: MemoryBank> {
    private var slot: [B]
    
    init(defaultBank: B = DefaultBank<A>()) {
        slot = [B](repeating: defaultBank, count: 1024 * 1024)
    }
    
    subscript(addr: A) -> Byte {
        get {
            let index = Int(addr >> A.bankIndexShift)
            let offset = addr & A(A.bankOffsetMask)
            return slot[index][B.Address(offset)]
        }
        set(byte) {
            let index = Int(addr >> A.bankIndexShift)
            let offset = addr & A(A.bankOffsetMask)
            slot[index][B.Address(offset)] = byte
        }
    }
    
    public func register(bank: B, at addr: A) {
        let index = Int(addr >> A.bankIndexShift)
        slot[index] = bank
    }
}

public protocol MemoryBank {
    associatedtype Address: GeneralAddress
    // read/ write byte at bank-local address
    subscript(addr: Address) -> Byte { get set }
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
