import SwiftUI

import Free86

struct InspectorPanel: View {
    @EnvironmentObject var appFsm: Fsm
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

    @FocusState var fieldInFocus: InspectorPanel.Field?

    @Environment(\.globalLayoutBucket) var layoutBucket
    @Environment(\.typography) var typography

    private var upperNumberValue: some View {
        @Bindable var panels = panels
        return NumericValue(value: $panels.upper, radix: 16, focused: $fieldInFocus, equals: .upper) {
            DSEG7Display(value: panels.upper)
                .font(.inspectorField)
        } customInputFilter: {
            return String($0.suffix(panels.upperInputDigits))
        } onSubmitPerform: {
            Task { try? await appFsm.transition(event: .SBM) }
        }
    }
    private var lowerNumberValue: some View {
        @Bindable var panels = panels
        return NumericValue(value: $panels.lower, radix: 16, focused: $fieldInFocus, equals: .lower) {
            DSEG7Display(value: panels.lower)
                .font(.inspectorField)
        } customInputFilter: {
            return String($0.suffix(panels.lowerInputDigits))
        } onSubmitPerform: {
            Task { try? await appFsm.transition(event: .SBM) }
        }
    }

    var body: some View {
        @Bindable var panels = panels
        VStack {
            upperNumberValue
            BinaryDisplay(value: $panels.upper, label: panels.upperBitLabel)
                .font(.registerBits)
                .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * typography.inspectorField)
                .overlay {
                    BitGroupLabel(label: panels.upperBitGroupLabel)
                        .font(.registerBits)
                        .padding(.top, 12)
                }
        }
        .selectable(value: .upper, selected: $panels.selectedInspectorField, action: { _ in fieldInFocus = .upper })
        .disabled(panels.upperDisabled)
        VStack {
            lowerNumberValue
            BinaryDisplay(value: $panels.lower, label: panels.lowerBitLabel)
                .font(.registerBits)
                .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * typography.inspectorField)
                .overlay {
                    BitGroupLabel(label: panels.lowerBitGroupLabel)
                        .font(.registerBits)
                        .padding(.top, 12)
                }
        }
        .selectable(value: .lower, selected: $panels.selectedInspectorField, action: { _ in fieldInFocus = .lower })
        .disabled(panels.lowerDisabled)
        BinaryDisplay(value: .constant(panels.eflags), label: Constant.bitLabelExtendedFlagsRegister)
            .font(.registerBits)
            .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * typography.inspectorField)
            .padding(.vertical, 4)
            .overlay {
                BitGroupLabel(label: Constant.bitGroupLabelExtendedFlagsRegister)
                    .font(.registerBits)
                    .padding(.top, 18)
            }
            .overlay(alignment: layoutBucket < .regular ? .top : .topTrailing) {
                Text("EFLAGS")
                    .font(layoutBucket < .regular ? .registerBits : .registerName)
                    .alignmentGuide(.top) { d in
                        d[.top] + (layoutBucket < .semiRegular ? 8 : layoutBucket < .regular ? 12 : 0)
                    }
                    .alignmentGuide(.trailing) { d in
                        d[.leading] - 16
                    }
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
