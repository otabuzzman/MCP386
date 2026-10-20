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
    var numberOfInputDigits = 8  // DWord

    /// mnemonic panel
    var instructionAddress: DWord = 0
    var instruction: Instruction = ("", 0)

    /// memory panel
    var selectedMemoryAddress: DWord?
    var scrollToMemoryAddress = 0
    var visibleMemoryDWords = 0..<1
}
