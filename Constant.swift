import SwiftUI

struct Constant {
    @MainActor static var memoryListSelectionRange: (lowerBound: Int, upperBound: Int) {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            return (3, 25 + 3)
        } else {
            return (1, 13 + 1)
        }
        #else
        return (3, 25 + 3)
        #endif
    }
    @MainActor static var displayFontSize: CGFloat {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            return 96.0
        } else {
            return 56.0
        }
        #else
        return 96.0
        #endif
    }
    @MainActor static var addressFontSize: CGFloat {
        return 1.1 * elementFontSize
    }
    @MainActor static var elementFontSize: CGFloat {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            return 24.0
        } else {
            return 24.0
        }
        #else
        return 24.0
        #endif
    }

    static let bitLabelExtendedFlagsRegister: [Int:String] = [
        0: "CF",
        2: "PF",
        4: "AF",
        6: "ZF",
        7: "SF",
        8: "TF",
        9: "IF",
        10: "DF",
        11: "OF",
        14: "NT",
        16: "RF",
        17: "VM",
        31: "31",
        ]
    static let bitLabelCR0: [Int:String] = [
        0: "PE",
        1: "MP",
        2: "EM",
        3: "TS",
        4: "ET",
        31: "PG",
        ]
    static let bitLabelCodeSegmentDescriptor: [Int:String] = [
        8: "A",
        9: "R",
        10: "C",
        12: "S",
        15: "P",
        22: "D",
        23: "G",
        ]
    static let bitLabelDataSegmentDescriptor: [Int:String] = [
        8: "A",
        9: "W",
        10: "E",
        12: "S",
        15: "P",
        22: "D",
        23: "G",
        ]
}
