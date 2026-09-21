import SwiftUI

import Free86

struct MemoryPanel: View {
    var scrollToAddress = 0
    @Binding var selectedAddress: DWord?

    @Environment(Device.self) var device

    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            ForEach(0..<4, id: \.self) { digit in
                ZStack {
                    DSEG7Display<Byte>(value: 8, size: Constant.elementFontSize)
                        .opacity(0)
                    Text("+\(digit)")
                }
            }
        }
        LazyList(
            items: device.mem,
            itemsPerRow: 4,
            startWithItem: scrollToAddress,
            reverseOrder: true,
            rowHeight: 32
        ) { index, items in
            HStack {
                Text(String(format: "#%08X", index))
                    .font(
                        .system(size: Constant.addressFontSize)
                        .monospaced()
                    )
                Spacer()
                HStack(spacing: 0) {
                    ForEach(0..<4) { item in
                        if let selectedAddress = selectedAddress {
                            DSEG7Display<Byte>(value: items[item], size: Constant.elementFontSize)
                                .foregroundStyle(selectedAddress == index + item ? Color.accentColor : Color.primary)
                        } else {
                            DSEG7Display<Byte>(value: items[item], size: Constant.elementFontSize)
                                .foregroundStyle(Color.primary)
                        }
                    }
                }
            }
            .padding(.vertical, -4)  // ?
            .selectable(value: DWord(index), selected: $selectedAddress)
        }
    }
}

#Preview {
    @Previewable @State var device = Device()
    @Previewable @State var address: DWord?
    MemoryPanel(scrollToAddress: 0x4711, selectedAddress: $address)
        .environment(device)
}
