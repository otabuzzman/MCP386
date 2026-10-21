import SwiftUI

import Free86

struct InspectorPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @FocusState var fieldInFocus: InspectorPanel.Field?

    private var lowerNumberValue: some View {
        @Bindable var panels = panels
        return NumericValue(value: $panels.lower, radix: 16, focused: $fieldInFocus, equals: .lower) {
            DSEG7Display(value: panels.lower, size: Constant.displayFontSize)
        } customInputFilter: {
            return String($0.suffix(panels.numberOfInputDigits))
        } onSubmitPerform: {
            appFsm.push(parameter: device)
            appFsm.push(parameter: panels)
            try? appFsm.transition(event: .SMT)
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
        case none, upper, lower
        /// Identifiable
        var id: String { rawValue }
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
