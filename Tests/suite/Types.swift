import XCTest
@testable import i80386

final class TestTypes: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testSwapDWordsInQWord() throws {
        [
            (qword: QWord(0xFEDCBA9876543210), expect: QWord(0x76543210FEDCBA98)),
            (qword: QWord(0x0123456789ABCDEF), expect: QWord(0x89ABCDEF01234567)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var qword = testCase.qword
            let l = qword.lowOrderDWord
            let h = qword.highOrderDWord
            qword.lowOrderDWord = h
            qword.highOrderDWord = l

            XCTAssertEqual(qword, testCase.expect)
        }
    }

    func testSwapWordsInDWord() throws {
        [
            (dword: DWord(0x76543210), expect: DWord(0x32107654)),
            (dword: DWord(0xFEDCBA98), expect: DWord(0xBA98FEDC)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var dword = testCase.dword
            let l = dword.lowOrderWord
            let h = dword.highOrderWord
            dword.lowOrderWord = h
            dword.highOrderWord = l

            XCTAssertEqual(dword, testCase.expect)
        }
    }

    func testSwapBytesInWord() throws {
        [
            (word: Word(0x3210), expect: Word(0x1032)),
            (word: Word(0x7654), expect: Word(0x5476)),
            (word: Word(0xBA98), expect: Word(0x98BA)),
            (word: Word(0xFEDC), expect: Word(0xDCFE)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var word = testCase.word
            let l = word.lowOrderByte
            let h = word.highOrderByte
            word.lowOrderByte = h
            word.highOrderByte = l

            XCTAssertEqual(word, testCase.expect)
        }
    }

    func testSwapBytesAndWordsInDWord() throws {
        [
            (dword: DWord(0x76543210), expect: DWord(0x10325476)),
            (dword: DWord(0xFEDCBA98), expect: DWord(0x98BADCFE)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var dword = testCase.dword
            let b0 = dword.lowOrderWord.lowOrderByte
            let b1 = dword.lowOrderWord.highOrderByte
            let b2 = dword.highOrderWord.lowOrderByte
            let b3 = dword.highOrderWord.highOrderByte
            dword.lowOrderWord.lowOrderByte = b3
            dword.lowOrderWord.highOrderByte = b2
            dword.highOrderWord.lowOrderByte = b1
            dword.highOrderWord.highOrderByte = b0

            XCTAssertEqual(dword, testCase.expect)
        }
    }

    func testSwapBytesWordsAndDWordsInQWord() throws {
        [
            (qword: QWord(0xFEDCBA9876543210), expect: QWord(0x1032547698BADCFE)),
            (qword: QWord(0x0123456789ABCDEF), expect: QWord(0xEFCDAB8967452301)),
        ].forEach { testCase in
            tearDown()
            setUp()

            var qword = testCase.qword
            let b0 = qword.lowOrderDWord.lowOrderWord.lowOrderByte
            let b1 = qword.lowOrderDWord.lowOrderWord.highOrderByte
            let b2 = qword.lowOrderDWord.highOrderWord.lowOrderByte
            let b3 = qword.lowOrderDWord.highOrderWord.highOrderByte
            let b4 = qword.highOrderDWord.lowOrderWord.lowOrderByte
            let b5 = qword.highOrderDWord.lowOrderWord.highOrderByte
            let b6 = qword.highOrderDWord.highOrderWord.lowOrderByte
            let b7 = qword.highOrderDWord.highOrderWord.highOrderByte
            qword.highOrderDWord.lowOrderWord.lowOrderByte = b3
            qword.highOrderDWord.lowOrderWord.highOrderByte = b2
            qword.highOrderDWord.highOrderWord.lowOrderByte = b1
            qword.highOrderDWord.highOrderWord.highOrderByte = b0
            qword.lowOrderDWord.lowOrderWord.lowOrderByte = b7
            qword.lowOrderDWord.lowOrderWord.highOrderByte = b6
            qword.lowOrderDWord.highOrderWord.lowOrderByte = b5
            qword.lowOrderDWord.highOrderWord.highOrderByte = b4

            XCTAssertEqual(qword, testCase.expect)
        }
    }
}
