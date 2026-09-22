import SwiftUI

import Free86

@Observable
class Panels {
    /// registers panel
    var registerInFocus: RegistersPanel.Name?

    /// inspector panel
    var upper: DWord = 0
    var lower: DWord = 0

    /// memory panel
    var memoryAdddressInFocus: DWord?
    var scrollToMemoryAdddress: DWord = 0
}
