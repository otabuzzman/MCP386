import XCTest
@testable import i80386

final class TestString: XCTestCase {
    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        super.tearDown()
    }

    func testIntegerAsPaddedString() throws {
        [
            (integer: Int(0x00000000), radix:  2, padToLength:  8, expect: "00000000"),
            (integer: Int(0x00000000), radix:  8, padToLength:  8, expect: "00000000"),
            (integer: Int(0x00000000), radix: 10, padToLength:  8, expect: "00000000"),
            (integer: Int(0x00000000), radix: 16, padToLength:  8, expect: "00000000"),
            (integer: Int(0x01234567), radix:  2, padToLength:  8, expect:      "1001000110100010101100111"),
            (integer: Int(0x01234567), radix:  2, padToLength: 26, expect:     "01001000110100010101100111"),
            (integer: Int(0x01234567), radix:  2, padToLength: 30, expect: "000001001000110100010101100111"),
            (integer: Int(0x01234567), radix:  8, padToLength: 10, expect: "0110642547"),
            (integer: Int(0x01234567), radix: 10, padToLength: 10, expect: "0019088743"),
            (integer: Int(0x01234567), radix: 16, padToLength:  6, expect:  "1234567"),
            (integer: Int(0x01234567), radix: 16, padToLength:  8, expect: "01234567"),
        ].forEach { testCase in
            tearDown()
            setUp()

            let result = String(testCase.integer, radix: testCase.radix, padToLength: testCase.padToLength)

            XCTAssertEqual(result, testCase.expect)
        }
    }
}
