import SwiftUI

struct NumericField<T>: View where T: FixedWidthInteger {
    var title = ""
    @Binding var value: T
    var radix = 10

    var customInputFilter: (String) -> String = { $0 }

    @State private var input = ""

    var body: some View {
        TextField(title, text: $input)
            .keyboardType(.asciiCapable)
            .autocorrectionDisabled()
            .onChange(of: input) { _, newValue in
                var input = String(newValue
                    .filterNumCharacters(radix: radix)
                    .removeLeadingZeroes()
                    .suffix(MemoryLayout<T>.size * 2))
                input = customInputFilter(input)
                if self.input == input { return }
                value = T(input, radix: radix) ?? 0
            }
            .onChange(of: value) { _, newValue in
                let input = String(newValue, radix: radix).uppercased()
                if self.input == input { return }
                self.input = input
            }
            .onAppear {
                input = String(value, radix: radix).uppercased()
            }
    }
}

#Preview {
    @Previewable @State var value: UInt16 = 0x4711
    NumericField(value: $value, radix: 16) {
        String($0.suffix(2))
    }
    .font(.system(size: 96))
}
