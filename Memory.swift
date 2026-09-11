import SwiftUI

import Free86

struct Memory: View {
    var address = 0

    @Environment(Device.self) var device

    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            ForEach(0..<4, id: \.self) { digit in
                ZStack {
                    DSEG7Display<UInt8>(value: 8, size: Constant.elementFontSize)
                        .opacity(0)
                    Text("+\(digit)")
                }
            }
        }
        LazyList(
            items: device.mem,
            itemsPerRow: 4,
            startWithItem: address,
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
                    ForEach(items, id: \.self) { byte in
                        DSEG7Display<UInt8>(value: byte, size: Constant.elementFontSize)
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable
    @State var address = 0x4711
    @State var device = Device()
    Memory(address: address)
        .environment(device)
}
