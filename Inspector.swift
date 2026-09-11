import SwiftUI

import Free86

struct Inspector: View {
    @Binding var upper: DWord
    @Binding var lower: DWord

    @Environment(Processor.self) var processor

    var body: some View {
        @Bindable var processor = processor

        DSEG7Display(value: upper, size: Constant.displayFontSize)
        BinaryDisplay(value: $upper)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)

        DSEG7Display(value: lower, size: Constant.displayFontSize)
        BinaryDisplay(value: $lower)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
        BinaryDisplay(value: $processor.register[.EFLAGS], label: Constant.bitLabelExtendedFlagsRegister)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
    }
}

#Preview {
    @Previewable
    @State var upper: UInt32 = 0xcafebabe
    @State var lower: UInt32 = 0xdeadc0de
    @State var processor = Processor()
    Inspector(upper: $upper, lower: $lower)
        .environment(processor)
}
