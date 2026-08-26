import SwiftUI

import Free86

struct ContentView: View {
    @State var upper: UInt32 = 0
    @State var lower: UInt32 = 0

    @State var memory: MemoryIO<DWord> = .init(capacity: 16 * 1024 * 1024)
    @State var address = 0

    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    var displayFontSize: Double {
        horizontalSizeClass == .compact ? 56 : 56
    }
    var addressFontSize: Double {
        1.1 * elementFontSize
    }
    var elementFontSize: Double {
        horizontalSizeClass == .compact ? 24 : 24
    }

    var body: some View {
        VStack {
            DSEG7Display(value: upper, size: displayFontSize)
            BinaryDisplay(value: $upper)
                .font(Font.system(size: 11, weight: .regular))
                .frame(width: Double(MemoryLayout.size(ofValue: upper)) * 1.62 * displayFontSize)

            DSEG7Display(value: lower, size: displayFontSize)
            BinaryDisplay(value: $lower, label: [0: "CF", 2: "PF", 4: "AF", 6: "ZF", 7: "SF", 11: "OF", 31: "31"])
                .font(Font.system(size: 11, weight: .regular))
                .frame(width: Double(MemoryLayout.size(ofValue: lower)) * 1.62 * displayFontSize)
        }

        VStack {
            HStack(spacing: 0) {
                Spacer()
                ForEach(0..<4, id: \.self) { digit in
                    ZStack {
                        DSEG7Display<UInt8>(value: 8, size: elementFontSize)
                            .opacity(0)
                        Text("+\(digit)")
                    }
                }
            }

            LazyList(
                items: memory,
                itemsPerRow: 4,
                startWithItem: address,
                reverseOrder: true,
                rowHeight: 32
            ) { index, items in
                HStack {
                    Text(String(format: "#%08X", index))
                        .font(
                            .system(size: addressFontSize)
                            .monospaced()
                        )
                    Spacer()
                    HStack(spacing: 0) {
                        ForEach(items, id: \.self) { byte in
                            DSEG7Display<UInt8>(value: byte, size: elementFontSize)
                        }
                    }
                }
            }
        }
    }
}
