import SwiftUI

import Free86

struct RegistersPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    private var transition: Void {
        appFsm.push(parameter: device)
        appFsm.push(parameter: panels)
        try? appFsm.transition(event: .LDR)
    }

    var body: some View {
        @Bindable var panels = panels
        Color.clear.frame(height: 32)  // pragma to prevent scroll on top
        BinaryDisplay(value: .constant(device.cpu.cr0), label: Constant.bitLabelCR0)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
            .selectable(value: .CR0, selected: $panels.selectedRegister, action: { transition })
        HStack {
            VStack(alignment: .trailing, spacing: 0) {
                DSEG7Display(value: device.cpu.cr3, size: Constant.elementFontSize)
                    .selectable(value: .CR3, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: device.cpu.cr2, size: Constant.elementFontSize)
                    .selectable(value: .CR2, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: device.cpu.idt.selector, size: Constant.elementFontSize)
                    // .selectable(value: .IDT, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.tr.selector, size: Constant.elementFontSize)
                    // .selectable(value: .TR, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.ldt.selector, size: Constant.elementFontSize)
                    // .selectable(value: .LDT, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.gdt.selector, size: Constant.elementFontSize)
                    // .selectable(value: .GDT, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.regs[.ESI], size: Constant.elementFontSize)
                    .selectable(value: .ESI, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: device.cpu.regs[.EDI], size: Constant.elementFontSize)
                    .selectable(value: .EDI, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display<DWord>(value: 0, size: Constant.elementFontSize)
                    .opacity(0)
                DSEG7Display(value: device.cpu.regs[.EBP], size: Constant.elementFontSize)
                    .selectable(value: .EBP, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: device.cpu.regs[.ESP], size: Constant.elementFontSize)
                    .selectable(value: .ESP, selected: $panels.selectedRegister, action: { transition })
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                DSEG7Display(value: device.cpu.segs[.GS].selector, size: Constant.elementFontSize)
                    // .selectable(value: .GS, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.segs[.FS].selector, size: Constant.elementFontSize)
                    // .selectable(value: .FS, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.segs[.DS].selector, size: Constant.elementFontSize)
                    // .selectable(value: .DS, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.segs[.SS].selector, size: Constant.elementFontSize)
                    // .selectable(value: .SS, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.segs[.CS].selector, size: Constant.elementFontSize)
                    // .selectable(value: .CS, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.segs[.ES].selector, size: Constant.elementFontSize)
                    // .selectable(value: .ES, selected: $panels.selectedRegister)
                DSEG7Display(value: device.cpu.regs[.EBX], size: Constant.elementFontSize)
                    .selectable(value: .EBX, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: device.cpu.regs[.EDX], size: Constant.elementFontSize)
                    .selectable(value: .EDX, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: device.cpu.regs[.ECX], size: Constant.elementFontSize)
                    .selectable(value: .ECX, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: device.cpu.regs[.EAX], size: Constant.elementFontSize)
                    .selectable(value: .EAX, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: device.cpu.eip, size: Constant.elementFontSize)
                    .selectable(value: .EIP, selected: $panels.selectedRegister, action: { transition })
            }
        }
    }
}

extension RegistersPanel {
    enum Field: Int, Identifiable {
        case EAX, ECX, EDX, EBX, ESP, EBP, ESI, EDI, EFLAGS, EIP, ES, CS, SS, DS, FS, GS, GDT, LDT, TR, IDT, CR0, CR2, CR3
        /// Identifiable
        var id: Int { rawValue }
    }
}

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    RegistersPanel()
        .environment(device)
        .environment(panels)
}
