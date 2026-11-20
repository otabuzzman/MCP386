import SwiftUI

import Free86

struct RegistersPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    private func transition(_ event: FsmEvent = .LDR) {
        try? appFsm.transition(event: event)
    }

    var body: some View {
        @Bindable var panels = panels
        Color.clear.frame(height: 32)  // pragma to prevent scroll on top
        BinaryDisplay(value: .constant(panels.cr0), label: Constant.bitLabelCR0)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .padding(4)
            .overlay(alignment: .trailing) {
                Text("CR0")
                    .monospaced()
                    .alignmentGuide(.trailing) { d in d[.leading] - 16 }
            }
            .disabled(true)
        HStack {
            VStack(alignment: .leading, spacing: 0) {  // top left column
                DSEG7Display(value: panels.cr3, size: Constant.elementFontSize)
                    .padding(4)
                    .disabled(true)
                DSEG7Display(value: panels.cr2, size: Constant.elementFontSize)
                    .padding(4)
                    .disabled(true)
                HStack {
                    DSEG7Display(value: panels.idt.shadow.base, size: Constant.elementFontSize)
                    DSEG7Display(value: Word(panels.idt.shadow.limit), size: Constant.elementFontSize)
                }
                .selectable(value: .IDT, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                HStack {
                    DSEG7Display(value: panels.gdt.shadow.base, size: Constant.elementFontSize)
                    DSEG7Display(value: Word(panels.gdt.shadow.limit), size: Constant.elementFontSize)
                }
                .selectable(value: .GDT, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                ZStack(alignment: .trailing) {
                    /// invisible view to stretch ZStack to required DWord width
                    DSEG7Display<DWord>(value: 0, size: Constant.elementFontSize)
                        .padding(4)
                        .opacity(0)
                    VStack(spacing: 0) {
                        DSEG7Display(value: panels.ldt.selector, size: Constant.elementFontSize)
                            .selectable(value: .LDT, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                        DSEG7Display(value: panels.tr.selector, size: Constant.elementFontSize)
                            .selectable(value: .TR, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                    }
                }
                DSEG7Display(value: panels.esi, size: Constant.elementFontSize)
                    .selectable(value: .ESI, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                DSEG7Display(value: panels.edi, size: Constant.elementFontSize)
                    .selectable(value: .EDI, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                HStack {
                    DSEG7Display(value: panels.exception.errorCode, size: Constant.elementFontSize)
                    DSEG7Display(value: panels.exception.id, size: Constant.elementFontSize)
                }
                .padding(4)
                DSEG7Display(value: panels.ebp, size: Constant.elementFontSize)
                    .selectable(value: .EBP, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                DSEG7Display(value: panels.esp, size: Constant.elementFontSize)
                    .selectable(value: .ESP, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
            }
            VStack(alignment: .leading, spacing: 0) {
                Group {
                    Text("CR3")
                    Text("CR2")
                    Text("IDT")
                    Text("GDT")
                    Text("LDT")
                    Text("TR")
                    Text("ESI")
                    Text("EDI")
                    Text("E/X")
                    Text("EBP")
                    Text("ESP")
                }
                .monospaced()
                .padding(6)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                Group {
                    Text("GS")
                    Text("FS")
                    Text("DS")
                    Text("SS")
                    Text("CS")
                    Text("ES")
                    Text("EBX")
                    Text("EDX")
                    Text("ECX")
                    Text("EAX")
                    Text("EIP")
                }
                .monospaced()
                .padding(6)
            }
            VStack(alignment: .trailing, spacing: 0) {  // top right column
                DSEG7Display(value: panels.gs.selector, size: Constant.elementFontSize)
                    .selectable(value: .GS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                DSEG7Display(value: panels.fs.selector, size: Constant.elementFontSize)
                    .selectable(value: .FS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                DSEG7Display(value: panels.ds.selector, size: Constant.elementFontSize)
                    .selectable(value: .DS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                DSEG7Display(value: panels.ss.selector, size: Constant.elementFontSize)
                    .selectable(value: .SS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                DSEG7Display(value: panels.cs.selector, size: Constant.elementFontSize)
                    .selectable(value: .CS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                DSEG7Display(value: panels.es.selector, size: Constant.elementFontSize)
                    .selectable(value: .ES, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                DSEG7Display(value: panels.ebx, size: Constant.elementFontSize)
                    .selectable(value: .EBX, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                DSEG7Display(value: panels.edx, size: Constant.elementFontSize)
                    .selectable(value: .EDX, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                DSEG7Display(value: panels.ecx, size: Constant.elementFontSize)
                    .selectable(value: .ECX, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                DSEG7Display(value: panels.eax, size: Constant.elementFontSize)
                    .selectable(value: .EAX, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                DSEG7Display(value: panels.eip, size: Constant.elementFontSize)
                    .selectable(value: .EIP, selected: $panels.selectedRegisterField, action: { _ in transition() })
            }
        }
    }
}

extension RegistersPanel {
    enum Field: Int, Identifiable, CaseIterable {
        case EAX, ECX, EDX, EBX, ESP, EBP, ESI, EDI, EFLAGS, EIP, ES, CS, SS, DS, FS, GS, IDT, GDT, LDT, TR, CR0, CR2, CR3
        var isSegmentRegister: Bool {
            switch self {
            case .ES, .CS, .SS, .DS, .FS, .GS, .IDT, .GDT:
                return true
            default:
                return false
            }
        }
        /// Identifiable
        var id: Int { rawValue }
    }
}

func updateRegistersPanel(_ panels: Panels, _ device: Device, _ field: RegistersPanel.Field? = nil) {
    if let register = field {
        switch register {
        case .EAX:
            panels.eax = device.cpu.regs[.EAX]
        case .ECX:
            panels.ecx = device.cpu.regs[.ECX]
        case .EDX:
            panels.edx = device.cpu.regs[.EDX]
        case .EBX:
            panels.ebx = device.cpu.regs[.EBX]
        case .ESP:
            panels.esp = device.cpu.regs[.ESP]
        case .EBP:
            panels.ebp = device.cpu.regs[.EBP]
        case .ESI:
            panels.esi = device.cpu.regs[.ESI]
        case .EDI:
            panels.edi = device.cpu.regs[.EDI]
        case .EFLAGS:
            panels.eflags = device.cpu.compileEflags()
        case .EIP:
            panels.eip = device.cpu.eip
        case .ES:
            panels.es = device.cpu.segs[.ES]
        case .CS:
            panels.cs = device.cpu.segs[.CS]
        case .SS:
            panels.ss = device.cpu.segs[.SS]
        case .DS:
            panels.ds = device.cpu.segs[.DS]
        case .FS:
            panels.fs = device.cpu.segs[.FS]
        case .GS:
            panels.gs = device.cpu.segs[.GS]
        case .GDT:
            panels.gdt = device.cpu.gdt
        case .LDT:
            panels.ldt = device.cpu.ldt
        case .TR:
            panels.tr = device.cpu.tr
        case .IDT:
            panels.idt = device.cpu.idt
        case .CR0:
            panels.cr0 = device.cpu.cr0
        case .CR2:
            panels.cr2 = device.cpu.cr2
        case .CR3:
            panels.cr3 = device.cpu.cr3
        }
    } else {
        for field in RegistersPanel.Field.allCases {
            updateRegistersPanel(panels, device, field)
        }
    }
}

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    RegistersPanel()
        .environment(device)
        .environment(panels)
}
