import Foundation
import Free86

extension MemoryIO<DWord> {
    convenience init(capacity: A) {
        assert(capacity % A(A.bankSize) == 0, "fatal error")
        self.init(defaultBank: DefaultBank<A>())
        for addr in stride(from: 0, to: capacity, by: A.bankSize) {
            self.register(bank: RAMBank<A>(), at: addr)
        }
    }
    func load(_ url: URL, at address: DWord) throws {
        let data = try Data(contentsOf: url)
        for (offset, byte) in data.enumerated() {
            self[address + DWord(offset)] = Byte(byte)
        }
    }
    func load(_ text: String, at address: DWord) throws {
        let data: Data
        if let file = Bundle.main.url(forResource: text, withExtension: "") {
            data = try Data(contentsOf: file)
        } else {
            data = text.data(using: .ascii)!
        }
        for (offset, byte) in data.enumerated() {
            self[address + DWord(offset)] = Byte(byte)
        }
    }
}

extension MemoryIO<DWord>: @retroactive Sequence { }
extension MemoryIO<DWord>: @retroactive Collection { }
extension MemoryIO<DWord>: @retroactive MutableCollection { }
extension MemoryIO<DWord>: @retroactive BidirectionalCollection { }
extension MemoryIO<DWord>: @retroactive RandomAccessCollection {
    public typealias Element = Byte

    public var startIndex: Int {
        0
    }
    public var endIndex: Int {
        count
    }
    /// A conforms to PhysicalAddress which can be DWord or QWord (aka UInt32 or UInt64).
    /// Conforming to Collection requires subscript index of type Int. MemoryIO extension thus
    /// constrained to DWord as QWord would not fit.
    public subscript(index: Int) -> Byte {
        get { self[A(index)] }
        set(byte) { self[A(index)] = byte }
    }
}
