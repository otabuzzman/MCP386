import SwiftUI

import Free86

struct Registers: View {
    @Binding var selected: Register.Name?

    @Environment(Processor.self) var processor
    
    var body: some View {
        @Bindable var processor = processor

        Color.clear.frame(height: 32)  // pragma to prevent scroll on top
        BinaryDisplay(value: $processor.register[.CR0], label: Constant.bitLabelCR0)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
            .selectable(value: .CR0, selected: $selected)
        HStack {
            DSEG7Display(value: processor.register[.CR3], size: Constant.elementFontSize)
                .selectable(value: .CR3, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.GS], size: Constant.elementFontSize)
                .selectable(value: .GS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.CR2], size: Constant.elementFontSize)
                .selectable(value: .CR2, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.FS], size: Constant.elementFontSize)
                .selectable(value: .FS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.IDT], size: Constant.elementFontSize)
                .selectable(value: .IDT, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.DS], size: Constant.elementFontSize)
                .selectable(value: .DS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.TR], size: Constant.elementFontSize)
                .selectable(value: .TR, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.SS], size: Constant.elementFontSize)
                .selectable(value: .SS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.LDT], size: Constant.elementFontSize)
                .selectable(value: .LDT, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.CS], size: Constant.elementFontSize)
                .selectable(value: .CS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.GDT], size: Constant.elementFontSize)
                .selectable(value: .GDT, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.ES], size: Constant.elementFontSize)
                .selectable(value: .ES, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.ESI], size: Constant.elementFontSize)
                .selectable(value: .ESI, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.EBX], size: Constant.elementFontSize)
                .selectable(value: .EBX, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.EDI], size: Constant.elementFontSize)
                .selectable(value: .EDI, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.EDX], size: Constant.elementFontSize)
                .selectable(value: .EDX, selected: $selected)
        }
        HStack {
            Spacer()
            DSEG7Display(value: processor.register[.ECX], size: Constant.elementFontSize)
                .selectable(value: .ECX, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.EBP], size: Constant.elementFontSize)
                .selectable(value: .EBP, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.EAX], size: Constant.elementFontSize)
                .selectable(value: .EAX, selected: $selected)
        }
        HStack {
            DSEG7Display(value: processor.register[.ESP], size: Constant.elementFontSize)
                .selectable(value: .ESP, selected: $selected)
            Spacer()
            DSEG7Display(value: processor.register[.EIP], size: Constant.elementFontSize)
                .selectable(value: .EIP, selected: $selected)
        }
    }
}

struct SelectableModifier: ViewModifier {
    let value: Register.Name
    let selected: Binding<Register.Name?>

    func body(content: Content) -> some View {
        content
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(selected.wrappedValue == value ? Color.accentColor : Color.clear)
            )
            .onTapGesture {
                withAnimation {
                    if selected.wrappedValue == value {
                        selected.wrappedValue = nil
                    } else {
                        selected.wrappedValue = value
                    }
                }
            }
    }
}

extension View {
    func selectable(value: Register.Name, selected: Binding<Register.Name?>) -> some View {
        self.modifier(SelectableModifier(value: value, selected: selected))
    }
}

#Preview {
    @Previewable
    @State var processor = Processor()
    @State var selected: Register.Name?
    Registers(selected: $selected)
        .environment(processor)
}
