import SwiftUI

import Free86

struct RegistersPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    private var transition: Void {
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
                DSEG7Display(value: panels.cr3, size: Constant.elementFontSize)
                    .selectable(value: .CR3, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: panels.cr2, size: Constant.elementFontSize)
                    .selectable(value: .CR2, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: panels.idt, size: Constant.elementFontSize)
                    .selectable(value: .IDT, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.tr, size: Constant.elementFontSize)
                    .selectable(value: .TR, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.ldt, size: Constant.elementFontSize)
                    .selectable(value: .LDT, selected: $panels.selectedRegister)
                DSEG7Display(value:panels.gdt, size: Constant.elementFontSize)
                    .selectable(value: .GDT, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.esi, size: Constant.elementFontSize)
                    .selectable(value: .ESI, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: panels.edi, size: Constant.elementFontSize)
                    .selectable(value: .EDI, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display<DWord>(value: 0, size: Constant.elementFontSize)
                    .opacity(0)
                DSEG7Display(value: panels.ebp, size: Constant.elementFontSize)
                    .selectable(value: .EBP, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: panels.esp, size: Constant.elementFontSize)
                    .selectable(value: .ESP, selected: $panels.selectedRegister, action: { transition })
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                DSEG7Display(value: panels.gs, size: Constant.elementFontSize)
                    .selectable(value: .GS, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.fs, size: Constant.elementFontSize)
                    .selectable(value: .FS, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.ds, size: Constant.elementFontSize)
                    .selectable(value: .DS, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.ss, size: Constant.elementFontSize)
                    .selectable(value: .SS, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.cs, size: Constant.elementFontSize)
                    .selectable(value: .CS, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.es, size: Constant.elementFontSize)
                    .selectable(value: .ES, selected: $panels.selectedRegister)
                DSEG7Display(value: panels.ebx, size: Constant.elementFontSize)
                    .selectable(value: .EBX, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: panels.edx, size: Constant.elementFontSize)
                    .selectable(value: .EDX, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: panels.ecx, size: Constant.elementFontSize)
                    .selectable(value: .ECX, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: panels.eax, size: Constant.elementFontSize)
                    .selectable(value: .EAX, selected: $panels.selectedRegister, action: { transition })
                DSEG7Display(value: panels.eip, size: Constant.elementFontSize)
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

func updateRegistersPanel(_ panels: Panels, _ device: Device) {
    /// general registers
    panels.eax = device.cpu.regs[.EAX]
    panels.ecx = device.cpu.regs[.ECX]
    panels.edx = device.cpu.regs[.EDX]
    panels.ebx = device.cpu.regs[.EBX]
    panels.esp = device.cpu.regs[.ESP]
    panels.ebp = device.cpu.regs[.EBP]
    panels.esi = device.cpu.regs[.ESI]
    panels.edi = device.cpu.regs[.EDI]
    /// flags register
    panels.eflags = device.cpu.eflags
    /// instruction pointer
    panels.eip = device.cpu.eip
    /// segment registers
    panels.es = device.cpu.segs[.ES].selector
    panels.cs = device.cpu.segs[.CS].selector
    panels.ss = device.cpu.segs[.SS].selector
    panels.ds = device.cpu.segs[.DS].selector
    panels.fs = device.cpu.segs[.FS].selector
    panels.gs = device.cpu.segs[.GS].selector
    /// descriptor table registers
    panels.gdt = device.cpu.gdt.selector
    panels.ldt = device.cpu.ldt.selector
    panels.tr = device.cpu.tr.selector
    panels.idt = device.cpu.idt.selector
    /// control registers
    panels.cr0 = device.cpu.cr0
    panels.cr2 = device.cpu.cr2
    panels.cr3 = device.cpu.cr3
}

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    RegistersPanel()
        .environment(device)
        .environment(panels)
}
