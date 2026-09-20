import SwiftUI

struct NumericValue<T, V>: View where T: FixedWidthInteger, V: View {
    @Binding var value: T
    var radix = 10
    let focused: FocusState<Bool>.Binding

    @ViewBuilder
    let focusControlOverlay: (
        _ isFocused: Bool,
        _ setFocus: @escaping (Bool) -> Void
    ) -> V

    var customInputFilter: (String) -> String = { $0 }
    var onSubmitPerform: (() -> Void)? = nil

    @State private var input = ""

    var body: some View {
        ZStack {
            // Invisible input field.
            TextField("", text: $input)
                .keyboardType(.asciiCapable)
                .autocorrectionDisabled()
                .focused(focused)
                .opacity(0)
                .frame(width: 0, height: 0)
            focusControlOverlay(focused.wrappedValue) {
                self.focused.wrappedValue = $0
            }
        }
        .onChange(of: input) { _, newValue in
            var input = String(newValue
                .filterNumCharacters(radix: radix)
                .removeLeadingZeroes()
                .suffix(MemoryLayout<T>.size * 2)
            )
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
        .onKeyPress(.return) {
            onSubmitPerform?()
            focused.wrappedValue = true
            return .handled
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
    @Previewable @State var value: UInt16 = 0x4711
    @Previewable @FocusState var focused: Bool
    NumericValue(value: $value, radix: 16, focused: $focused) { isFocused, setFocus in
        Text(String(value, radix: 16).uppercased())
            .font(.system(size: 96))
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isFocused ? .blue : .gray)
            )
            .onTapGesture {
                setFocus(!isFocused)
            }
    } customInputFilter: {
        String($0.suffix(2))
    } onSubmitPerform: {
        print("submitted")
    }
}
