import SwiftUI

enum NumberSystem: String {
    case binary = "01"
    case octal  = "01234567"
    case decimal = "0123456789"
    case hexadecimal = "0123456789ABCDEF"
}

struct SevenSegmentDisplay<T>: View where T: FixedWidthInteger {
    @Binding var digits: String
    var numberSystem: NumberSystem = .decimal
    var customBitLabel: [Int:String]?

    @FocusState var isKeyboardFocused: Bool
    let totalNumberOfDigits = MemoryLayout<T>.size * 2
    let totalNumberOfBits = MemoryLayout<T>.size * 8 - 1
    
    var body: some View {
        ZStack {
            /// invisible TextField for keyboard focus
            TextField("", text: $digits)
                .keyboardType(.asciiCapable)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .focused($isKeyboardFocused)
                .opacity(0)
                .frame(width: 1, height: 1)
                .onChange(of: digits) { _, newValue in
                    filterAndFormatInput(newValue)
                }
            /// the actual display
            HStack(spacing: 8) {
                ForEach(0..<totalNumberOfDigits, id: \.self) { index in
                    let digit = getDigit(at: index)

                    VStack(spacing: 4) {
                        /// digit
                        ZStack {
                            /// backgound digit with all segemnts off
                            Text("8")
                                .foregroundStyle(digit.isEmpty ? Color(.systemGray6) : Color(.systemGray5))
                            /// the actual digit
                            Text(digit)
                                .foregroundStyle(Color.primary)
                                .onTapGesture {
                                    isKeyboardFocused = true
                                }
                        }
                        /// interactive 4-bit binary indicator
                        HStack(spacing: 2) {
                            ForEach(0..<4, id: \.self) { bit in
                                let isBitSet = isBitSet(for: digit, at: bit)

                                VStack(spacing: 0) {
                                    RoundedRectangle(cornerRadius: 1)
                                        .fill(getBitColor(for: digit, isBitSet))
                                        .frame(width: 11, height: 8)
                                        /// expand interactive zone
                                        .padding(.vertical, 4)
                                        .padding(.horizontal, 1)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            toggleBit(at: index, bitIndex: bit)
                                        }
                                        .disabled(!isKeyboardFocused)
                                    let bitLabelIndex = totalNumberOfBits - (index * 4 + bit)
                                    let defaultBitLabel = bitLabelIndex % 4 == 0 || bitLabelIndex == totalNumberOfBits ? bitLabelIndex.description : ""
                                    Text(customBitLabel?[bitLabelIndex] ?? defaultBitLabel)
                                        .font(.system(size: 10, design: .monospaced))
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                }
            }
            .font(.custom("DSEG7Classic-Regular", size: 96))
            .padding(.top, 4)
            .padding(.horizontal, -5)
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(
                    isKeyboardFocused ? Color.accentColor : Color(.systemGray4),
                    lineWidth: isKeyboardFocused ? 2 : 1
                )
            )
        }
        .onAppear {
            if digits.isEmpty {
                digits = "0"
            }
        }
    }

    /// toggle bit at posittion 0 to 3 for given digit
    private func toggleBit(at digitIndex: Int, bitIndex: Int) {
        let emptyDigits = totalNumberOfDigits - digits.count
        /// empty digit set to 0
        let character = digitIndex < emptyDigits ? "0" : getDigit(at: digitIndex)
        guard
            let intValue = Int(character, radix: 16)
        else { return }
        /// toggle bit (3 is left/ MSB, 0 is right/ LSB)
        let shiftAmount = 3 - bitIndex
        let newIntValue = intValue ^ (1 << shiftAmount)
        let newCharacter = String(newIntValue, radix: 16).uppercased()
        /// if tapped digit is empty, insert new character left...
        if digitIndex < emptyDigits {
            digits = newCharacter + digits
        /// ...otherwise replace character in string
        } else {
            var currentDigits = Array(digits)
            currentDigits[digitIndex - emptyDigits] = Character(newCharacter)
            digits = String(currentDigits)
        }
        filterAndFormatInput(digits)
    }
    
    private func getDigit(at index: Int) -> String {
        let emptyDigits = totalNumberOfDigits - digits.count
        if index < emptyDigits {
            return ""
        } else {
            let stringIndex = digits.index(digits.startIndex, offsetBy: index - emptyDigits)
            return String(digits[stringIndex])
        }
    }

    private func isBitSet(for digit: String, at bitIndex: Int) -> Bool {
        guard
            !digit.isEmpty,
            let intValue = Int(digit, radix: 16)
        else { return false }
        let shiftAmount = 3 - bitIndex
        return (intValue & (1 << shiftAmount)) != 0
    }
    
    private func getBitColor(for digit: String, _ isBitSet: Bool) -> Color {
        if digit.isEmpty {
            return Color(.systemGray6)
        }
        if isBitSet {
            return Color.primary
        } else {
            return Color(.systemGray5)
        }
    }
    
    private func filterAndFormatInput(_ input: String) {
        /// ensure hexadecimal characters
        var filtered = input.uppercased().filter { numberSystem.rawValue.contains($0) }
        if filtered.isEmpty {
            filtered = "0"
        }
        /// remove leading zeros
        while filtered.hasPrefix("0") && filtered.count > 1 {
            filtered.removeFirst()
        }
        /// fit to number of digits
        if filtered.count > totalNumberOfDigits {
            filtered = String(filtered.suffix(totalNumberOfDigits))
        }
        if filtered != digits {
            digits = filtered
        }
    }
}

#Preview("SevenSegmentDisplay") {
    @Previewable
    @State var hexDigits = ""
    
    VStack(spacing: 30) {
        SevenSegmentDisplay<UInt16>(digits: $hexDigits, numberSystem: .hexadecimal)
        Text("\(Int(hexDigits, radix: 16) ?? 0)")
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
