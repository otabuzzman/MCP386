import SwiftUI

import Free86

struct InspectorPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @FocusState var fieldInFocus: InspectorPanel.Field?

    private var upperNumberValue: some View {
        @Bindable var panels = panels
        return NumericValue(value: $panels.upper, radix: 16, focused: $fieldInFocus, equals: .upper) {
            DSEG7Display(value: panels.upper, size: Constant.displayFontSize)
        } customInputFilter: {
            return String($0.suffix(panels.upperInputDigits))
        } onSubmitPerform: {
            try? appFsm.transition(event: .SBM)
        }
    }
    private var lowerNumberValue: some View {
        @Bindable var panels = panels
        return NumericValue(value: $panels.lower, radix: 16, focused: $fieldInFocus, equals: .lower) {
            DSEG7Display(value: panels.lower, size: Constant.displayFontSize)
        } customInputFilter: {
            return String($0.suffix(panels.lowerInputDigits))
        } onSubmitPerform: {
            try? appFsm.transition(event: .SBM)
        }
    }

    var body: some View {
        @Bindable var panels = panels
        VStack {
            upperNumberValue
            BinaryDisplay(value: $panels.upper, label: panels.upperBitLabel)
                .font(Font.system(size: 11, weight: .regular))
                .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
                .overlay(content: {
                    BitGroupLabel(label: panels.upperBitGroupLabel)
                        .padding(.top, 12)
                })
        }
        .padding(.top, 8)
        .selectable(value: .upper, selected: $panels.selectedInspectorField, action: { _ in fieldInFocus = .upper })
        .disabled(panels.upperDisabled)
        VStack {
            lowerNumberValue
            BinaryDisplay(value: $panels.lower, label: panels.lowerBitLabel)
                .font(Font.system(size: 11, weight: .regular))
                .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
                .overlay(content: {
                    BitGroupLabel(label: panels.lowerBitGroupLabel)
                        .padding(.top, 12)
                })
        }
        .padding(.top, 8)
        .selectable(value: .lower, selected: $panels.selectedInspectorField, action: { _ in fieldInFocus = .lower })
        .disabled(panels.lowerDisabled)
        BinaryDisplay(value: .constant(panels.eflags), label: Constant.bitLabelExtendedFlagsRegister)
            .font(Font.system(size: 11, weight: .regular))
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
            .overlay(alignment: .trailing) {
                Text("EFLAGS")
                    .monospaced()
                    .alignmentGuide(.trailing) { d in d[.leading] - 16 }
            }
    }
}

extension InspectorPanel {
    enum Field: String, Identifiable {
        case upper, lower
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
