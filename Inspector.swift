import SwiftUI

import Free86

struct Inspector: View {
    @Binding var upper: DWord
    @Binding var lower: DWord

    @Environment(Device.self) var device

    var body: some View {
        @State var eflags = device.cpu.eflags

        DSEG7Display(value: upper, size: Constant.displayFontSize)
        BinaryDisplay(value: $upper)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
        DSEG7Display(value: lower, size: Constant.displayFontSize)
        BinaryDisplay(value: $lower)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
        BinaryDisplay(value: $eflags, label: Constant.bitLabelExtendedFlagsRegister)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
    }
}

#Preview {
    @Previewable @State var upper: UInt32 = 0xcafebabe
    @Previewable @State var lower: UInt32 = 0xdeadc0de
    @Previewable @State var device = Device()
    Inspector(upper: $upper, lower: $lower)
        .environment(device)
}
