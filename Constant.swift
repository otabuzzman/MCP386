import SwiftUI

struct Constant {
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
}
