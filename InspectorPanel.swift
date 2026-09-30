import SwiftUI

import Free86

struct InspectorPanel: View {
    @Environment(Device.self) var device
    @Environment(Panels.self) var panels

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
            DSEG7Display(value: panels.lower, size: Constant.displayFontSize)
            BinaryDisplay(value: $panels.lower)
                .font(Font.system(size: 11, weight: .regular))
                .frame(width: CGFloat(MemoryLayout<DWord>.size) * 1.62 * Constant.displayFontSize)
        }
        .padding(.top, 8)
        .disabled(panels.selectedInspectorField != .lower)
        .selectable(value: .lower, selected: $panels.selectedInspectorField)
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

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var panels = Panels()
    InspectorPanel()
        .environment(device)
        .environment(panels)
}
