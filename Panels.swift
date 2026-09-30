import SwiftUI

import Free86

@Observable
class Panels {
    /// registers panel
    var registerInFocus: RegistersPanel.Field?

    /// inspector panel
    var inspectorFieldInFocus: InspectorPanel.Field?
    var upper: DWord = 0
    var lower: DWord = 0
    var lowerNumberOfInputDigits = MemoryLayout<DWord>.size * 2

    /// memory panel
    var memoryAdddressInFocus: DWord?
    var scrollToMemoryAddress = 0
}
