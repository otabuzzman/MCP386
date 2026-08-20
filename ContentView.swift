import SwiftUI

import Free86

struct ContentView: View {
    @State var digits = "0" { didSet { if digits.count == 0 { digits = "0" } } }
    @State var value: UInt16 = 0

    @State var memory: MemoryIO<DWord> = .init(capacity: 16 * 1024 * 1024)
    @State var startWithAddress = 0

    @FocusState var isKeyboardFocused: Bool

    var body: some View {
        ZStack {
            let digitSize: Double = 96

            /// invisible TextField for keyboard focus
            TextField("", text: $digits)
                .keyboardType(.asciiCapable)
                .autocorrectionDisabled()
                .focused($isKeyboardFocused)
                .allowsHitTesting(false)
                .opacity(0)
                .frame(width: 1, height: 1)
                .onChange(of: digits) { _, newValue in
                    let filtered = String(newValue
                        .filterHexCharacters()
                        .removeLeadingZeroes()
                        .suffix(4))
                    if filtered != digits {
                        digits = filtered
                    }
                }
            // CompoundDisplay<UInt16>(digits: $digits, size: digitSize)
            VStack {
                DSEG7Display<UInt16>(value: value, size: digitSize)
                BinaryDisplay<UInt16>(value: $value)
                    .frame(width: 3.28 * digitSize)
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

        Text(String(format: "0x%04X", value))

        LazyList(
            items: memory,
            itemsPerRow: 4,
            startWithItem: startWithAddress,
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

extension String {
    func filterHexCharacters() -> String {
        self.uppercased().filter { "0123456789ABCDEF".contains($0) }
    }
    func removeLeadingZeroes() -> String {
        self.replacingOccurrences(of: "^0+", with: "", options: .regularExpression)
    }
}
