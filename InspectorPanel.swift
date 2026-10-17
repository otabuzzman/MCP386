import SwiftUI

import Free86
import Zydis

struct InspectorPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @FocusState var fieldInFocus: InspectorPanel.Field?

    private var disassemble: String {
        var bytes = [ZyanU8](repeating: 0, count: 0x20).enumerated().map { offset, _ in
            device.mem[panels.upper + DWord(offset)]
        }
        var instruction = ZydisDisassembledInstruction()
        let zyan_status = ZydisDisassembleIntel(
            ZYDIS_MACHINE_MODE_LONG_64,
            ZyanU64(panels.upper),
            &bytes, bytes.count,
            &instruction
        )
        return zyan_status & 0x80000000 == 0 ? instruction.mnemonic : "inv"
    }

    private var lowerNumberValue: some View {
        @Bindable var panels = panels
        return NumericValue(value: $panels.lower, radix: 16, focused: $fieldInFocus, equals: .lower) {
            DSEG7Display(value: panels.lower, size: Constant.displayFontSize)
        } customInputFilter: {
            return String($0.suffix(panels.numberOfInputDigits))
        } onSubmitPerform: {
            appFsm.push(parameter: device)
            appFsm.push(parameter: panels)
            try? appFsm.transition(event: .UPD)
        }
    }

    var body: some View {
        @Bindable var panels = panels
        VStack {
            DSEG7Display(value: panels.upper, size: Constant.displayFontSize)
            BinaryDisplay(value: $panels.upper)
                .font(Font.system(size: 11, weight: .regular))
                .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
        }
        .padding(.top, 8)
        .disabled(panels.selectedInspectorField != .upper)
        .selectable(value: .upper, selected: $panels.selectedInspectorField)
        VStack {
            lowerNumberValue
            BinaryDisplay(value: $panels.lower)
                .font(Font.system(size: 11, weight: .regular))
                .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
        }
        .padding(.top, 8)
        .disabled(panels.selectedInspectorField != .lower)
        .selectable(value: .lower, selected: $panels.selectedInspectorField)
        .onChange(of: panels.selectedInspectorField) {
            if panels.selectedInspectorField == .lower {
                fieldInFocus = .lower
            } else {
                fieldInFocus = .upper
            }
        }
        BinaryDisplay(value: .constant(device.cpu.eflags), label: Constant.bitLabelExtendedFlagsRegister)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .disabled(true)
    }
}

extension InspectorPanel {
    enum Field: String, Identifiable {
        case upper, lower
        /// Identifiable
        var id: String { rawValue }
    }
}

extension ZydisDisassembledInstruction {
    var mnemonic: String {
        /// https://forums.swift.org/t/c-char-array-to-swift-string/59749/4
        withUnsafePointer(to: self.text) {
            guard
                let cString = $0.pointer(to: \.0)
            else { return "" }
            return String(cString: cString)
        }
    }
}

/// https://developer.apple.com/forums/thread/72120?answerId=699159022#699159022h
extension UnsafePointer {
    func pointer<Property>(to property: KeyPath<Pointee, Property>) -> UnsafePointer<Property>? {
        guard
            let offset = MemoryLayout<Pointee>.offset(of: property)
        else { return nil }
        return (UnsafeRawPointer(self) + offset).assumingMemoryBound(to: Property.self)
    }
}

#Preview {
    @Previewable @StateObject var appFsm = Fsm(startWithState: .OFF)
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    InspectorPanel()
        .environmentObject(appFsm)
        .environment(device)
        .environment(panels)
}
