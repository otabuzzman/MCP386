import SwiftUI

import Free86

struct Registers: View {
    @Binding var selectedRegister: FsmState?

    @Environment(Device.self) var device

    var body: some View {
        @State var cr0 = device.cpu.cr0

        Color.clear.frame(height: 32)  // pragma to prevent scroll on top
        BinaryDisplay(value: $cr0, label: Constant.bitLabelCR0)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
            .selectable(value: .CR0, selected: $selectedRegister)
        HStack {
            DSEG7Display(value: device.cpu.cr3, size: Constant.elementFontSize)
                .selectable(value: .CR3, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.GS].selector, size: Constant.elementFontSize)
                .selectable(value: .GS, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.cr2, size: Constant.elementFontSize)
                .selectable(value: .CR2, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.FS].selector, size: Constant.elementFontSize)
                .selectable(value: .FS, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.idt.selector, size: Constant.elementFontSize)
                .selectable(value: .IDT, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.DS].selector, size: Constant.elementFontSize)
                .selectable(value: .DS, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.tr.selector, size: Constant.elementFontSize)
                .selectable(value: .TR, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.SS].selector, size: Constant.elementFontSize)
                .selectable(value: .SS, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.ldt.selector, size: Constant.elementFontSize)
                .selectable(value: .LDT, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.CS].selector, size: Constant.elementFontSize)
                .selectable(value: .CS, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.gdt.selector, size: Constant.elementFontSize)
                .selectable(value: .GDT, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.segs[.ES].selector, size: Constant.elementFontSize)
                .selectable(value: .ES, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.regs[.ESI], size: Constant.elementFontSize)
                .selectable(value: .ESI, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.regs[.EBX], size: Constant.elementFontSize)
                .selectable(value: .EBX, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.regs[.EDI], size: Constant.elementFontSize)
                .selectable(value: .EDI, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.regs[.EDX], size: Constant.elementFontSize)
                .selectable(value: .EDX, selected: $selectedRegister)
        }
        HStack {
            Spacer()
            DSEG7Display(value: device.cpu.regs[.ECX], size: Constant.elementFontSize)
                .selectable(value: .ECX, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.regs[.EBP], size: Constant.elementFontSize)
                .selectable(value: .EBP, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.regs[.EAX], size: Constant.elementFontSize)
                .selectable(value: .EAX, selected: $selectedRegister)
        }
        HStack {
            DSEG7Display(value: device.cpu.regs[.ESP], size: Constant.elementFontSize)
                .selectable(value: .ESP, selected: $selectedRegister)
            Spacer()
            DSEG7Display(value: device.cpu.eip, size: Constant.elementFontSize)
                .selectable(value: .EIP, selected: $selectedRegister)
        }
    }
}

#Preview {
    @Previewable
    @State var device = Device()
    @State var register: FsmState?
    Registers(selectedRegister: $register)
        .environment(device)
}
