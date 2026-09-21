import SwiftUI

import Free86

struct RegistersPanel: View {
    @Binding var selectedRegister: RegistersPanel.Name?

    @Environment(Device.self) var device

    var body: some View {
        Color.clear.frame(height: 32)  // pragma to prevent scroll on top
        BinaryDisplay(value: .constant(device.cpu.cr0), label: Constant.bitLabelCR0)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
            .selectable(value: .CR0, selected: $selectedRegister)
        HStack {
            VStack(alignment: .trailing, spacing: 0) {
                DSEG7Display(value: device.cpu.cr3, size: Constant.elementFontSize)
                    .selectable(value: .CR3, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.cr2, size: Constant.elementFontSize)
                    .selectable(value: .CR2, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.idt.selector, size: Constant.elementFontSize)
                    .selectable(value: .IDT, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.tr.selector, size: Constant.elementFontSize)
                    .selectable(value: .TR, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.ldt.selector, size: Constant.elementFontSize)
                    .selectable(value: .LDT, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.gdt.selector, size: Constant.elementFontSize)
                    .selectable(value: .GDT, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.regs[.ESI], size: Constant.elementFontSize)
                    .selectable(value: .ESI, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.regs[.EDI], size: Constant.elementFontSize)
                    .selectable(value: .EDI, selected: $selectedRegister)
                DSEG7Display<DWord>(value: 0, size: Constant.elementFontSize)
                    .opacity(0)
                DSEG7Display(value: device.cpu.regs[.EBP], size: Constant.elementFontSize)
                    .selectable(value: .EBP, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.regs[.ESP], size: Constant.elementFontSize)
                    .selectable(value: .ESP, selected: $selectedRegister)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                DSEG7Display(value: device.cpu.segs[.GS].selector, size: Constant.elementFontSize)
                    .selectable(value: .GS, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.segs[.FS].selector, size: Constant.elementFontSize)
                    .selectable(value: .FS, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.segs[.DS].selector, size: Constant.elementFontSize)
                    .selectable(value: .DS, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.segs[.SS].selector, size: Constant.elementFontSize)
                    .selectable(value: .SS, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.segs[.CS].selector, size: Constant.elementFontSize)
                    .selectable(value: .CS, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.segs[.ES].selector, size: Constant.elementFontSize)
                    .selectable(value: .ES, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.regs[.EBX], size: Constant.elementFontSize)
                    .selectable(value: .EBX, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.regs[.EDX], size: Constant.elementFontSize)
                    .selectable(value: .EDX, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.regs[.ECX], size: Constant.elementFontSize)
                    .selectable(value: .ECX, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.regs[.EAX], size: Constant.elementFontSize)
                    .selectable(value: .EAX, selected: $selectedRegister)
                DSEG7Display(value: device.cpu.eip, size: Constant.elementFontSize)
                    .selectable(value: .EIP, selected: $selectedRegister)
            }
        }
    }
}

extension RegistersPanel {
    enum Name: String, Identifiable {
        case EAX, ECX, EDX, EBX, ESP, EBP, ESI, EDI, EFLAGS, EIP, ES, CS, SS, DS, FS, GS, GDT, LDT, TR, IDT, CR0, CR2, CR3
        /// Identifiable
        var id: String { rawValue }
    }
}

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var register: RegistersPanel.Name?
    RegistersPanel(selectedRegister: $register)
        .environment(device)
}
