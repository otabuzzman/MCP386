import SwiftUI

import Free86

struct ContentView: View {
    @State var input = "0"
    @State var value: UInt16 = 0

    @State var memory: MemoryIO<DWord> = .init(capacity: 16 * 1024 * 1024)
    @State var address = 0

    @FocusState var isKeyboardFocused: Bool

    var body: some View {
        ZStack {
            let digitSize: Double = 96

            /// invisible TextField for keyboard focus
            NumericField(value: $value, radix: 16)
                .focused($isKeyboardFocused)
                .allowsHitTesting(false)
                .opacity(0)
                .frame(width: 1, height: 1)
            VStack {
                DSEG7Display(value: value, size: digitSize)
                BinaryDisplay(value: $value, label: [0: "CF", 2: "PF", 4: "AF", 6: "ZF", 7: "SF", 11: "OF", 15: "15"])
                    .font(Font.system(size: 8, weight: .bold))
                    .frame(width: 3.24 * digitSize)
                    .disabled(!isKeyboardFocused)
            }
        }
        .padding()
        .overlay(RoundedRectangle(cornerRadius: 10)
            .stroke(
                isKeyboardFocused ? Color.accentColor : Color(.systemGray4),
                lineWidth: isKeyboardFocused ? 2 : 1
            )
        )
        .onTapGesture {
            isKeyboardFocused.toggle()
        }
        .onAppear {
            memory.st(at: 0, dword: 0xc0febabe)
            memory.st16(at: 0x42, word: 0x55aa)
            memory.st(at: 0xfffffc, dword: 0xdeadc0de)
        }

        HStack {
            Text("#")
            NumericField(title: "Memory address", value: $address, radix: 16)
                .border(Color(.systemGray4))
            Button(action: {
                address = memory.count
            }, label: {
                Label("", systemImage: "backward.end.fill")
                    .rotationEffect(Angle(degrees: 90))
            })
            Button(action: {
                address = 0
            }, label: {
                Label("", systemImage: "forward.end.fill")
                    .rotationEffect(Angle(degrees: 90))
            })
        }
        .foregroundStyle(.primary)

        LazyList(
            items: memory,
            itemsPerRow: 4,
            startWithItem: address,
            reverseOrder: true,
            rowHeight: 32
        ) { index, items in
            HStack {
                let digitSize: Double = 24

                Text(String(format: "#%08X", index))
                    .font(.system(size: 1.1 * digitSize).monospaced())
                HStack(spacing: 0) {
                    ForEach(items, id: \.self) { byte in
                        DSEG7Display<UInt8>(value: byte, size: digitSize)
                    }
                }
            }
        }
    }
}
