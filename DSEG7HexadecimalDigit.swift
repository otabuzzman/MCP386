import SwiftUI

struct DSEG7HexadecimalDigit: View {
    @Binding var value: Int
    var size: Double
    
    @State private var digit = "-"
    @FocusState private var isKeyboardFocused: Bool
    
    var body: some View {
        ZStack {
            /// invisible TextField for keyboard focus
            TextField("", text: $digit)
                .focused($isKeyboardFocused)
                .opacity(0)
                .keyboardType(.asciiCapable)
                .onChange(of: digit) { oldInput, newInput in
                    if let newLastCharacter = newInput.last {
                        if newLastCharacter.isHexDigit {
                            digit = String(newLastCharacter)  // yields another onChange
                            value = Int(digit, radix: 16) ?? 0
                        } else {
                            digit = oldInput
                        }
                    }
                }
            /// backgound digit with all segemnts off
            Text("8")
                .font(Font.custom("DSEG7Classic-Regular", size: size))
                .foregroundStyle(Color(.systemGray6))
            /// the actual digit
            Text(String(value, radix: 16))
                .font(Font.custom("DSEG7Classic-Regular", size: size))            
                .cornerRadius(4)
                .onTapGesture {
                    isKeyboardFocused = true
                }
        }
    }
}

#Preview("DSEG7HexadecimalDigit") {
    @Previewable
    @State var value: Int = 2

    DSEG7HexadecimalDigit(value: $value, size: 96)
    Text("\(value)")
}
