import XCTest
@testable import i80386

final class I80387: XCTestCase {
    var ram: RAM!
    var cpu: I80386!

    override func setUp() {
        super.setUp()

        ram = RAM(Array<Byte>(repeating: 0, count: 0x100000))
        cpu = I80386(ram)

        cpu.reset()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testFetchByte() throws {
        tearDown()
        setUp()

        ram[DWord(0xFFF0)] = 0x10
        let byte = cpu.fetchByte()

        XCTAssertEqual(byte, 0x10)
        XCTAssertEqual(DWord(0xFFF1), cpu.EIP)
    }

    func testFetchWord() throws {
        tearDown()
        setUp()

        ram[DWord(0xFFF1)] = 0x32
        ram[DWord(0xFFF0)] = 0x10
        let word = cpu.fetchWord()

        XCTAssertEqual(word, 0x3210)
        XCTAssertEqual(DWord(0xFFF2), cpu.EIP)
    }

    func testFetchDWord() throws {
        tearDown()
        setUp()

        ram[DWord(0xFFF3)] = 0x76
        ram[DWord(0xFFF2)] = 0x54
        ram[DWord(0xFFF1)] = 0x32
        ram[DWord(0xFFF0)] = 0x10
        let dword = cpu.fetchDWord()

        XCTAssertEqual(dword, 0x76543210)
        XCTAssertEqual(DWord(0xFFF4), cpu.EIP)
    }
}
