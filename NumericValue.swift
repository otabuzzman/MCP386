import SwiftUI

struct NumericValue<T, F, V>: View where T: FixedWidthInteger, F: Hashable, V: View {
    @Binding var value: T
    var radix = 10
    let focused: FocusState<F>.Binding
    let equals: F

    @ViewBuilder
    let focusControlOverlay: () -> V

    var customInputFilter: (String) -> String = { $0 }
    var onSubmitPerform: (() -> Void)? = nil

    @State private var input = ""

    var body: some View {
        ZStack {
            // Invisible input field.
            TextField("", text: $input)
                .keyboardType(.asciiCapable)
                .autocorrectionDisabled()
                .focused(focused, equals: equals)
                .opacity(0.01)
                .frame(width: 1, height: 1)
            focusControlOverlay()
        }
        .onChange(of: input) { _, newValue in
            var input = String(newValue
                .filterNumCharacters(radix: radix)
                .removeLeadingZeroes()
                .suffix(MemoryLayout<T>.size * 2)
            )
            input = customInputFilter(input)
            value = T(input, radix: radix) ?? 0
        }
        .onChange(of: value) { _, newValue in
            input = String(newValue, radix: radix).uppercased()
        }
        .onAppear {
            input = String(value, radix: radix).uppercased()
        }
        .onKeyPress(.return) {
            onSubmitPerform?()
            focused.wrappedValue = equals
            return .handled
        }
    }
}

#Preview {
    @Previewable @State var value: UInt16 = 0x4711
    @Previewable @FocusState var focused: Bool
    NumericValue(value: $value, radix: 16, focused: $focused, equals: true) {
        Text(String(value, radix: 16).uppercased())
            .font(.inspectorField)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(focused ? .blue : .gray)
            )
            .onTapGesture {
                focused.toggle()
            }
    } customInputFilter: {
        String($0.suffix(2))
    } onSubmitPerform: {
        print("submitted")
    }
}
