import SwiftUI

import Free86

struct Registers: View {
    @Environment(Processor.self) var processor
    
    var body: some View {
        @Bindable var processor = processor

        Color.clear.frame(height: 32)  // pragma to prevent scroll on top
        BinaryDisplay(value: $processor.register[.CR0], label: Constant.bitLabelCR0)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
        HStack {
            DSEG7Display(value: processor.register[.CR3], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.FS], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.CR2], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.DS], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.IDT], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.DS], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.TR], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.SS], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.LDT], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.CS], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.GDT], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.ES], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.ESI], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.EBX], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.EDI], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.EDX], size: Constant.elementFontSize)
        }
        HStack {
            Spacer()
            DSEG7Display(value: processor.register[.ECX], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.EBP], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.EAX], size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.register[.ESP], size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.register[.EIP], size: Constant.elementFontSize)
        }
    }
}

#Preview {
    @Previewable
    @State var processor = Processor()
    Registers()
        .environment(processor)
}
