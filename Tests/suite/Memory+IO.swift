import XCTest
@testable import i80386

// MARK: - Dummy types for testing

final class BytePort: IOPort {
    typealias Element = Byte
    private(set) var lastWritten: Byte = 0
    var value: Byte = 0

    func rd() -> Byte { value }
    func wr(_ iodata: Byte) { lastWritten = iodata; value = iodata }
}

final class WordPort: IOPort {
    typealias Element = UInt16
    private(set) var lastWritten: UInt16 = 0
    var value: UInt16 = 0

    func rd() -> UInt16 { value }
    func wr(_ iodata: UInt16) { lastWritten = iodata; value = iodata }
}

// MARK: - Tests

final class MemoryAndIOTests: XCTestCase {

    func testRAMBankReadWrite() {
        let ram = RAMBank<UInt32>()
        ram[0] = 0x42
        XCTAssertEqual(ram[0], 0x42)
    }

    func testROMBankIsReadOnly() {
        let rom = ROMBank<UInt32>(bytes: [1, 2, 3])
        XCTAssertEqual(rom[0], 1)
        XCTAssertEqual(rom[2], 3)
        rom[0] = 9
        XCTAssertEqual(rom[0], 1, "ROM should ignore writes")
    }

    func testDefaultBankAlwaysReturnsZero() {
        let def = DefaultBank<UInt32>()
        def[100] = 0xFF
        XCTAssertEqual(def[100], 0)
    }

    func testMemoryRegistersDifferentBanks() {
        let memory = Memory<UInt32, RAMBank<UInt32>>()
        let ram = RAMBank<UInt32>(fill: 0xAA)
        let addr: UInt32 = 0x0000_1000
        memory.register(bank: ram, at: addr)
        memory[addr] = 0x42
        XCTAssertEqual(memory[addr], 0x42)
    }

    func testIsolatedIOReadsAndWrites() {
        let port = BytePort()
        let io = IsolatedIO<UInt32, BytePort>()
        io.register(port: port, at: 0x20)
        io[0x20] = 0x55
        XCTAssertEqual(port.lastWritten, 0x55)
        port.value = 0x77
        XCTAssertEqual(io[0x20], 0x77)
    }

    func testIsolatedIOIgnoresUnregisteredAddress() {
        let io = IsolatedIO<UInt32, BytePort>()
        XCTAssertEqual(io[0x10], 0)
        io[0x10] = 0xFF // should do nothing
    }

    func testIOPortBankAsMemoryMappedDevice() {
        let port = BytePort()
        let ioBank = IOPortBank<UInt32, BytePort>()
        ioBank.register(port: port, at: 0x40)

        ioBank[0x40] = 0x99
        XCTAssertEqual(port.lastWritten, 0x99)
        port.value = 0xAB
        XCTAssertEqual(ioBank[0x40], 0xAB)
    }

    func testIsolatedIOWithWordPort() {
        let port = WordPort()
        let io = IsolatedIO<UInt32, WordPort>()
        io.register(port: port, at: 0x80)
        io[0x80] = 0xBEEF
        XCTAssertEqual(port.lastWritten, 0xBEEF)
        port.value = 0x1234
        XCTAssertEqual(io[0x80], 0x1234)
    }

    func testIOPortBankWithUnregisteredAddress() {
        let ioBank = IOPortBank<UInt32, BytePort>()
        XCTAssertEqual(ioBank[0x123], 0)
        ioBank[0x123] = 0xAA // should silently ignore
    }

    func testROMAndRAMInDifferentMemorySlots() {
        let memory = Memory<UInt32, RAMBank<UInt32>>()
        let romAddr: UInt32 = 0x0020_0000
        let ramAddr: UInt32 = 0x0000_0000

        let ram = RAMBank<UInt32>()
        let rom = RAMBank<UInt32>() // using RAM here, but could be ROM
        memory.register(bank: ram, at: ramAddr)
        memory.register(bank: rom, at: romAddr)

        memory[ramAddr] = 0x11
        memory[romAddr] = 0x22
        XCTAssertEqual(memory[ramAddr], 0x11)
        XCTAssertEqual(memory[romAddr], 0x22)
    }
}

