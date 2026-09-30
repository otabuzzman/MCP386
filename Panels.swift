import SwiftUI

import Free86

@Observable
class Panels {
    /// registers panel
    var selectedRegister: RegistersPanel.Field?

    /// inspector panel
    var selectedInspectorField: InspectorPanel.Field?
    var upper: DWord = 0
    var lower: DWord = 0
    var lowerNumberOfInputDigits = MemoryLayout<DWord>.size * 2

    /// memory panel
    var selectedMemoryAddress: DWord?
    var scrollToMemoryAddress = 0
}
