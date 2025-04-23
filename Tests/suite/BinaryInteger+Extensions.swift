import XCTest
@testable import i80386

final class TestBinaryInteger: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testGetBitsFromQWord() throws {
        [
            (qword: QWord(0x0000000000000001), bitsAtPosition:   0, numberOfBits:  1, expect: QWord(0x0000000000000001)),
            (qword: QWord(0x0000000000000001), bitsAtPosition:  64, numberOfBits:  1, expect: QWord(0x0000000000000001)),
            (qword: QWord(0x8000000000000000), bitsAtPosition:  63, numberOfBits:  1, expect: QWord(0x0000000000000001)),
            (qword: QWord(0x8000000000000000), bitsAtPosition:  63, numberOfBits:  4, expect: QWord(0x0000000000000001)),
            (qword: QWord(0x0123456789ABCDEF), bitsAtPosition:  35, numberOfBits:  5, expect: QWord(0x000000000000000C)),
            (qword: QWord(0x0123456789ABCDEF), bitsAtPosition:  48, numberOfBits:  8, expect: QWord(0x0000000000000023)),
            (qword: QWord(0x0123456789ABCDEF), bitsAtPosition: 112, numberOfBits: 72, expect: QWord(0x0000000000000023)),
        ].forEach { testCase in
            tearDown()
            setUp()

            let result = testCase.qword.getBits(at: testCase.bitsAtPosition, count: testCase.numberOfBits)

            XCTAssertEqual(result, testCase.expect)
        }
    }

    func testSetBitsInQWord() throws {
        [
            (qword: QWord(0x0123456789ABCDEF), bitsAtPosition:  48, replaceWith: QWord(0x0000000000004567), numberOfBits: 16, expect: QWord(0x4567456789ABCDEF)),
            (qword: QWord(0x0123456789ABCDEF), bitsAtPosition:  64, replaceWith: QWord(0x0000000000004567), numberOfBits: 16, expect: QWord(0x0123456789AB4567)),
            (qword: QWord(0x0123456789ABCDEF), bitsAtPosition:  56, replaceWith: QWord(0x0000000000004567), numberOfBits: 16, expect: QWord(0x6723456789ABCDEF)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var result = testCase.qword
            result.setBits(at: testCase.bitsAtPosition, to: testCase.replaceWith, count: testCase.numberOfBits)

            XCTAssertEqual(result, testCase.expect)
        }
    }

    func testQWordAsBinString() throws {
        [
            (qword: QWord(0x0000000000000000), expect: "00000000.00000000.00000000.00000000.00000000.00000000.00000000.00000000"),
            (qword: QWord(0xFFFFFFFFFFFFFFFF), expect: "11111111.11111111.11111111.11111111.11111111.11111111.11111111.11111111"),
            (qword: QWord(0x55AA55AA55AA55AA), expect: "01010101.10101010.01010101.10101010.01010101.10101010.01010101.10101010"),
            (qword: QWord(0xFEDCBA9876543210), expect: "11111110.11011100.10111010.10011000.01110110.01010100.00110010.00010000"),
            (qword: QWord(0x0123456789ABCDEF), expect: "00000001.00100011.01000101.01100111.10001001.10101011.11001101.11101111"),
        ].forEach { testCase in
            tearDown()
            setUp()

            let result = testCase.qword.asBitString()

            XCTAssertEqual(result, testCase.expect)
        }
    }

    func testQWordAsHexString() throws {
        [
            (qword: QWord(0x0000000000000000), expect: "0000000000000000"),
            (qword: QWord(0xFFFFFFFFFFFFFFFF), expect: "FFFFFFFFFFFFFFFF"),
            (qword: QWord(0x55AA55AA55AA55AA), expect: "55AA55AA55AA55AA"),
            (qword: QWord(0xFEDCBA9876543210), expect: "FEDCBA9876543210"),
            (qword: QWord(0x0123456789ABCDEF), expect: "0123456789ABCDEF"),
        ].forEach { testCase in
            tearDown()
            setUp()

            let result = testCase.qword.asHexString()

            XCTAssertEqual(result, testCase.expect)
        }
    }
}
