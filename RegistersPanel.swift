import SwiftUI

import Free86

struct RegistersPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @Environment(\.horizontalSizeClass) var sizeClass
    @Environment(\.typography) var typography

    private func transition(_ event: FsmEvent = .LDR) {
        Task { try? await appFsm.transition(event: event) }
    }

    var body: some View {
        @Bindable var panels = panels
        Color.clear.frame(height: 32)  // pragma to prevent scroll on top
        BinaryDisplay(value: .constant(panels.cr0), label: Constant.bitLabelCR0)
            .font(.registerBits)
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * typography.inspectorField)
            .padding(4)
            .overlay(alignment: sizeClass == .compact ? .top : .trailing) {
                Text("CR0")
                    .font(sizeClass == .compact ? .registerBits : .registerName)
                    .alignmentGuide(.top) { d in
                        d[.top] + 8
                    }
                    .alignmentGuide(.trailing) { d in
                        d[.leading] - 16
                    }
            }
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {  // top left column
                    HStack(spacing: 0) {
                        Text("CR3")
                            .font(.registerName)
                        DSEG7Display(value: panels.cr3)
                            .padding(4)
                            .disabled(true)
                    }
                    HStack(spacing: 0) {
                        Text("CR2")
                            .font(.registerName)
                        DSEG7Display(value: panels.cr2)
                            .padding(4)
                            .disabled(true)
                    }
                    HStack(spacing: 0) {
                        Text("IDT")
                            .font(.registerName)
                        HStack {
                            DSEG7Display(value: panels.idt.shadow.base)
                            DSEG7Display(value: Word(panels.idt.shadow.limit))
                        }
                        .selectable(value: .IDT, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                    }
                    HStack(spacing: 0) {
                        Text("GDT")
                            .font(.registerName)
                        HStack {
                            DSEG7Display(value: panels.gdt.shadow.base)
                            DSEG7Display(value: Word(panels.gdt.shadow.limit))
                        }
                        .selectable(value: .GDT, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                    }
                    HStack(spacing: 0) {
                        Text("LDT")
                            .font(.registerName)
                        ZStack(alignment: .trailing) {
                            /// invisible view to stretch ZStack to required DWord width
                            DSEG7Display<DWord>(value: 0)
                                .padding(4)
                                .opacity(0)
                                .overlay {
                                    HStack(spacing: 0) {
                                        Spacer()
                                        DSEG7Display(value: panels.ldt.selector)
                                            .selectable(value: .LDT, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                                    }
                                }
                        }
                    }
                    HStack(spacing: 0) {
                        Text("TR ")
                            .font(.registerName)
                        ZStack(alignment: .trailing) {
                            /// invisible view to stretch ZStack to required DWord width
                            DSEG7Display<DWord>(value: 0)
                                .padding(4)
                                .opacity(0)
                                .overlay {
                                    HStack(spacing: 0) {
                                        Spacer()
                                        DSEG7Display(value: panels.tr.selector)
                                            .selectable(value: .TR, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                                    }
                                }
                        }
                    }
                }
                .font(.register)
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {  // top right column
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.gs.selector)
                            .selectable(value: .GS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                        Text(" GS")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.fs.selector)
                            .selectable(value: .FS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                        Text(" FS")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.ds.selector)
                            .selectable(value: .DS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                        Text(" DS")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.ss.selector)
                            .selectable(value: .SS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                        Text(" SS")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.cs.selector)
                            .selectable(value: .CS, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                        Text(" CS")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.es.selector)
                            .selectable(value: .ES, selected: $panels.selectedRegisterField, action: { transition($0 ? .LDR : .SLD) })
                        Text(" ES")
                            .font(.registerName)
                    }
                }
            }
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {  // bottom left column
                    HStack(spacing: 0) {
                        Text("ESI")
                            .font(.registerName)
                        DSEG7Display(value: panels.esi)
                            .selectable(value: .ESI, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                    }
                    HStack(spacing: 0) {
                        Text("EDI")
                            .font(.registerName)
                        DSEG7Display(value: panels.edi)
                            .selectable(value: .EDI, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                    }
                    HStack(spacing: 0) {
                        Text("E/X")
                            .font(.registerName)
                        ZStack(alignment: .leading) {
                            /// invisible view to stretch ZStack to required DWord width
                            DSEG7Display<DWord>(value: 0)
                                .padding(4)
                                .opacity(0)
                                .overlay {
                                    HStack(spacing: 0) {
                                        DSEG7Display(value: Word(panels.exception.errorCode & 0xffff))
                                        Spacer()
                                        DSEG7Display(value: panels.exception.id)
                                    }
                                    .padding(4)
                                }
                        }
                    }
                    HStack(spacing: 0) {
                        Text("EBP")
                            .font(.registerName)
                        DSEG7Display(value: panels.ebp)
                            .selectable(value: .EBP, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                    }
                    HStack(spacing: 0) {
                        Text("ESP")
                            .font(.registerName)
                        DSEG7Display(value: panels.esp)
                            .selectable(value: .ESP, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {  // bottom right column
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.ebx)
                            .selectable(value: .EBX, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                        Text("EBX")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.edx)
                            .selectable(value: .EDX, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                        Text("EDX")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.ecx)
                            .selectable(value: .ECX, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                        Text("ECX")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.eax)
                            .selectable(value: .EAX, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                        Text("EAX")
                            .font(.registerName)
                    }
                    HStack(spacing: 0) {
                        DSEG7Display(value: panels.eip)
                            .selectable(value: .EIP, selected: $panels.selectedRegisterField, action: { if $0 { transition() } })
                        Text("EIP")
                            .font(.registerName)
                    }
                }
            }
        }
        .font(.register)
        .padding(.bottom, 8)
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
