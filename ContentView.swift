import SwiftUI

import Free86

struct ContentView: View {
    @State var digits = "0" { didSet { if digits.count == 0 { digits = "0" } } }

    var memory: MemoryIO<DWord> = .init(capacity: 16 * 1024 * 1024)

    @FocusState var isKeyboardFocused: Bool

    var body: some View {
        ZStack {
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
            DSEG7Display<UInt16>(digits: $digits, bitIndicatorLabel: [:])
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
        Text("\(Int(digits, radix: 16) ?? 0)")
        LazyList(items: memory, rowHeight: 42) { value in
            HStack {
                Text(String(format: "0x%08X", value))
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
