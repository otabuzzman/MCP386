import SwiftUI

import Free86

struct Registers: View {
    @Binding var selected: FsmState?

    @Environment(Device.self) var device
    
    var body: some View {
        @State var cr0 = device.cpu.cr0

        Color.clear.frame(height: 32)  // pragma to prevent scroll on top
        BinaryDisplay(value: $cr0, label: Constant.bitLabelCR0)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
            .selectable(value: .CR0, selected: $selected)
        HStack {
            DSEG7Display(value: device.cpu.cr3, size: Constant.elementFontSize)
                .selectable(value: .CR3, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.GS].selector, size: Constant.elementFontSize)
                .selectable(value: .GS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.cr2, size: Constant.elementFontSize)
                .selectable(value: .CR2, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.FS].selector, size: Constant.elementFontSize)
                .selectable(value: .FS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.idt.selector, size: Constant.elementFontSize)
                .selectable(value: .IDT, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.DS].selector, size: Constant.elementFontSize)
                .selectable(value: .DS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.tr.selector, size: Constant.elementFontSize)
                .selectable(value: .TR, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.SS].selector, size: Constant.elementFontSize)
                .selectable(value: .SS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.ldt.selector, size: Constant.elementFontSize)
                .selectable(value: .LDT, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.CS].selector, size: Constant.elementFontSize)
                .selectable(value: .CS, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.gdt.selector, size: Constant.elementFontSize)
                .selectable(value: .GDT, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.ES].selector, size: Constant.elementFontSize)
                .selectable(value: .ES, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.regs[.ESI], size: Constant.elementFontSize)
                .selectable(value: .ESI, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.regs[.EBX], size: Constant.elementFontSize)
                .selectable(value: .EBX, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.regs[.EDI], size: Constant.elementFontSize)
                .selectable(value: .EDI, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.regs[.EDX], size: Constant.elementFontSize)
                .selectable(value: .EDX, selected: $selected)
        }
        HStack {
            Spacer()
            DSEG7Display(value: device.cpu.regs[.ECX], size: Constant.elementFontSize)
                .selectable(value: .ECX, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.regs[.EBP], size: Constant.elementFontSize)
                .selectable(value: .EBP, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.regs[.EAX], size: Constant.elementFontSize)
                .selectable(value: .EAX, selected: $selected)
        }
        HStack {
            DSEG7Display(value: device.cpu.regs[.ESP], size: Constant.elementFontSize)
                .selectable(value: .ESP, selected: $selected)
            Spacer()
            DSEG7Display(value: device.cpu.eip, size: Constant.elementFontSize)
                .selectable(value: .EIP, selected: $selected)
        }
    }
}

struct SelectableModifier<T: Identifiable & Equatable>: ViewModifier {
    let value: T
    let selected: Binding<T?>
    var action: ((T?, T?) -> Void)?

    func body(content: Content) -> some View {
        content
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(selected.wrappedValue?.id == value.id ? Color.accentColor : Color.clear)
            )
            .onTapGesture {
                let oldValue = selected.wrappedValue
                let newValue = selected.wrappedValue?.id == value.id ? nil : value
                action?(oldValue, newValue)
                withAnimation {
                    selected.wrappedValue = newValue
                }
            }
    }
}

extension View {
    func selectable(value: FsmState, selected: Binding<FsmState?>) -> some View {
        self.modifier(SelectableModifier(value: value, selected: selected))
    }
}

#Preview {
    @Previewable
    @State var device = Device()
    @State var selected: FsmState?
    Registers(selected: $selected)
        .environment(device)
}
