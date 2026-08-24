import SwiftUI

struct NumericField<T>: View where T: FixedWidthInteger {
    var title = ""
    @Binding var value: T
    var radix = 10
    
    @State
    private var input = ""
    
    var body: some View {
        TextField(title, text: $input)
            .keyboardType(.asciiCapable)
            .autocorrectionDisabled()
            .onChange(of: input) { _, newValue in
                input = String(newValue
                    .filterNumCharacters(radix: radix)
                    .removeLeadingZeroes()
                    .suffix(MemoryLayout<T>.size * 2))
                value = T(input, radix: radix) ?? 0
            }
    }
}

extension String {
    func filterNumCharacters(radix: Int) -> String {
        switch radix {
        case 2, 8, 10, 16:
            let allowed = String("0123456789ABCDEF".prefix(radix))
            return uppercased().filter { allowed.contains($0) }
        default:
            return ""
        }
    }
    func removeLeadingZeroes() -> String {
        replacingOccurrences(of: "^0+", with: "", options: .regularExpression)
    }
}

#Preview {
    @Previewable
    @State var value: UInt16 = 0

    NumericField<UInt16>(value: $value)
}
