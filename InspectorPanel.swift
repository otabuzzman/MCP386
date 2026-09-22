import SwiftUI

import Free86

struct InspectorPanel: View {
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    var body: some View {
        @Bindable var panels = panels
        DSEG7Display(value: panels.upper, size: Constant.displayFontSize)
        BinaryDisplay(value: $panels.upper)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
        DSEG7Display(value: panels.lower, size: Constant.displayFontSize)
        BinaryDisplay(value: $panels.lower)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
        BinaryDisplay(value: .constant(device.cpu.eflags), label: Constant.bitLabelExtendedFlagsRegister)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
    }
}

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    InspectorPanel()
        .environment(device)
        .environment(panels)
}
