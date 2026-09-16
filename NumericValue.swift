import SwiftUI

struct NumericValue<T, FocusOverlay>: View
where
    T: FixedWidthInteger,
    FocusOverlay: View
{
    @Binding var value: T
    let focus: FocusState<Bool>.Binding

    var radix = 10

    @ViewBuilder
    let focusOverlay: (_ isFocused: Bool, _ setFocus: @escaping (Bool) -> Void) -> FocusOverlay

    @State private var input = ""

    var body: some View {
        ZStack {
            // Invisible input field.
            TextField("", text: $input)
                .keyboardType(.asciiCapable)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .focused(focus)
                .frame(width: 1, height: 1)
                .opacity(0.01)


            // Caller-controlled focus UI.
            focusOverlay(focus.wrappedValue) { focused in
                focus.wrappedValue = focused
            }
        }
        .onAppear {
            input = String(value, radix: radix).uppercased()
        }
        .onChange(of: input) { _, newValue in
            let filtered = String(
                newValue
                    .filterNumCharacters(radix: radix)
                    .removeLeadingZeroes()
                    .suffix(MemoryLayout<T>.size * 2)
            )

            if filtered != newValue {
                input = filtered
            }

            value = T(filtered, radix: radix) ?? 0
        }
        .onChange(of: value) { _, newValue in
            let newInput = String(newValue, radix: radix).uppercased()

            if newInput != input {
                input = newInput
            }
        }
    }
}

#Preview {
    @Previewable @State var value: UInt16 = 0x1234
    @Previewable @FocusState var focused: Bool

    NumericValue(
        value: $value,
        focus: $focused,
        radix: 16
    ) { isFocused, setFocus in
        // Visible value representation.
        Text(String(value).uppercased())

        Button {
            setFocus(!isFocused)
        } label: {
            RoundedRectangle(cornerRadius: 4)
                .stroke(isFocused ? .blue : .gray)
        }
    }
    .frame(width: 100, height: 40)
}
