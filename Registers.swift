import SwiftUI

struct Registers: View {
    @Environment(Processor.self) var processor
    
    var body: some View {
        @Bindable var processor = processor

        Color.clear.frame(height: 32)  // pragma to catch scroll on top
        BinaryDisplay(value: $processor.cr0, label: Constant.bitLabelCR0)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: Double(MemoryLayout.size(ofValue: processor.cr0)) * 1.62 * Constant.displayFontSize)
            .disabled(true)
        HStack {
            DSEG7Display(value: processor.cr3, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.fs, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.cr2, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.ds, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.idt, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.ds, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.tr, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.ss, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.ldt, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.cs, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.gdt, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.es, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.esi, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.ebx, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.edi, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.edx, size: Constant.elementFontSize)
        }
        HStack {
            Spacer()
            DSEG7Display(value: processor.ecx, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.ebp, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.eax, size: Constant.elementFontSize)
        }
        HStack {
            DSEG7Display(value: processor.esp, size: Constant.elementFontSize)
            Spacer()
            DSEG7Display(value: processor.eip, size: Constant.elementFontSize)
        }
    }
}

#Preview {
    @Previewable
    @State var processor = Processor()
    Registers()
        .environment(processor)
}
