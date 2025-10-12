import XCTest
@testable import i80386

// A simple mock port to test I/O
final class MockPort: IOPort {
    typealias IOData = UInt8
    private(set) var lastWritten: UInt8 = 0
    var readValue: UInt8 = 0
    
    func rd() -> UInt8 { readValue }
    func wr(_ iodata: UInt8) { lastWritten = iodata }
}

// MARK: - Tests

final class MemorySystemTests: XCTestCase {
    
    // --- DefaultBank Tests ---
    func testDefaultBankAlwaysZero() {
        let bank = DefaultBank<UInt32>()
        XCTAssertEqual(bank[0], 0)
        XCTAssertEqual(bank[1234], 0)
        let copy = bank
        copy[0] = 0xAA
        XCTAssertEqual(copy[0], 0, "DefaultBank should ignore writes")
    }
    
    // --- RAMBank Tests ---
    func testRAMBankReadWrite() {
        let ram = RAMBank<UInt32>()
        ram[0] = 0x12
        ram[1] = 0x34
        XCTAssertEqual(ram[0], 0x12)
        XCTAssertEqual(ram[1], 0x34)
    }
    
    func testRAMBankWrapsOffset() {
        let ram = RAMBank<UInt32>()
        let size = UInt32.bankSize
        ram[UInt32(size)] = 0xAB
        XCTAssertEqual(ram[0], 0xAB, "Address should wrap at bank size boundary")
    }
    
    // --- ROMBank Tests ---
    func testROMBankInitializationAndReadOnly() {
        let bytes: [UInt8] = [1, 2, 3, 4]
        let rom = ROMBank<UInt32>(bytes: bytes)
        XCTAssertEqual(rom[0], 1)
        XCTAssertEqual(rom[3], 4)
        XCTAssertEqual(rom[1000], 0, "Uninitialized area should be zero")
        rom[0] = 0xFF
        XCTAssertEqual(rom[0], 1, "ROMBank should ignore writes")
    }
    
    func testROMBankTruncatesExcessData() {
        let largeData = Array(repeating: UInt8(0x55), count: UInt32.bankSize * 2)
        let rom = ROMBank<UInt32>(bytes: largeData)
        XCTAssertEqual(rom[UInt32(UInt32.bankSize - 1)], 0x55)
        XCTAssertEqual(rom[UInt32(UInt32.bankSize)], 0x55, "ROM should wrap correctly within mask")
    }
    
    // --- Memory Integration Tests ---
    func testMemoryReadWriteAcrossBanks() {
        let memory = Memory<RAMBank<UInt32>>(defaultBank: RAMBank<UInt32>())
        let addr1: UInt32 = 0x0000_0010
        let addr2: UInt32 = 0x0000_2000 // crosses to next bank
        memory[addr1] = 0xAA
        memory[addr2] = 0xBB
        XCTAssertEqual(memory[addr1], 0xAA)
        XCTAssertEqual(memory[addr2], 0xBB)
    }
    
    func testMemoryRegistersDifferentBanks() {
        let memory = Memory<RAMBank<UInt32>>(defaultBank: RAMBank<UInt32>())
        let rom = ROMBank<UInt32>(bytes: [0x11, 0x22, 0x33])
        let romAddr: UInt32 = 0x0000_4000 // bank #1
        memory.register(bank: rom, at: romAddr)
        XCTAssertEqual(memory[romAddr], 0x11)
        XCTAssertEqual(memory[romAddr + 1], 0x22)
    }
    
    func testMemoryBoundaryAccess() {
        let memory = Memory<RAMBank<UInt32>>(defaultBank: RAMBank<UInt32>())
        let maxAddr: UInt32 = UInt32(1024 * 1024 * UInt32.bankSize - 1)
        memory[maxAddr] = 0xFE
        XCTAssertEqual(memory[maxAddr], 0xFE, "Should access final byte of address space")
    }
    
    // --- IOPortBank Tests ---
    func testIOPortReadWrite() {
        let io = IOPortBank<UInt32, MockPort>()
        let port = MockPort()
        io.register(port: port, at: 0x10)
        
        // Write should call port.wr()
        io[0x10] = 0xAB
        XCTAssertEqual(port.lastWritten, 0xAB)
        
        // Read should return port.rd()
        port.readValue = 0xCD
        XCTAssertEqual(io[0x10], 0xCD)
    }
    
    func testIOPortIgnoresUnmappedAddress() {
        let io = IOPortBank<UInt32, MockPort>()
        io[0x10] = 0xAB // no port mapped
        XCTAssertEqual(io[0x10], 0)
    }
    
    func testIOPortMaskingWithinBank() {
        let io = IOPortBank<UInt32, MockPort>()
        let port = MockPort()
        io.register(port: port, at: 0xFFF) // last address in 4k bank
        io[0x1_0FFF] = 0x55 // same offset in next bank (should still hit same port)
        XCTAssertEqual(port.lastWritten, 0x55)
    }
    
    // --- 64-bit Address Space (Large Model) ---
    func testLargeModelAddressing() {
        let memory = Memory<RAMBank<UInt64>>(defaultBank: RAMBank<UInt64>())
        let addr: UInt64 = 0x0000_0000_2000_0000
        memory[addr] = 0x42
        XCTAssertEqual(memory[addr], 0x42)
    }
    
    func testLargeModelBankMasking() {
        let ram = RAMBank<UInt64>()
        let size = UInt64.bankSize
        ram[UInt64(size)] = 0xEE
        XCTAssertEqual(ram[0], 0xEE)
    }
}
