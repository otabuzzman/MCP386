import SwiftUI

struct CompoundDisplay<T>: View where T: FixedWidthInteger {
    @Binding var digits: String
    var size: Double
    var bitIndicatorLabel: [Int:String]?
    var bitIndicatorControl: BitIndicatorControl = .show

    private let totalNumberOfDigits = MemoryLayout<T>.size * 2
    
    enum BitIndicatorControl {
        case show
        case hide
        case omit
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalNumberOfDigits, id: \.self) { index in
                let digit = getDigit(at: index)

                VStack(spacing: 4) {
                    ZStack {
                        /// background digit with all segments off
                        Text("8")
                            .foregroundStyle(Color(.systemGray6))
                        /// the actual digit
                        Text(digit)
                            .foregroundStyle(Color.primary)
                    }
                    /// interactive 4-bit binary indicator
                    if bitIndicatorControl != .omit {
                        HStack(spacing: 2) {
                            ForEach(0..<4, id: \.self) { bit in
                                let isBitSet = isBitSet(for: digit, at: bit)
                                
                                VStack(spacing: 0) {
                                    RoundedRectangle(cornerRadius: 1)
                                        .fill(isBitSet ? Color.primary : Color(.systemGray6))
                                        .frame(
                                            width: max(12, 0.14 * size),
                                            height: max(8, min(12, 0.14 * size))
                                        )
                                        /// expand interactive zone
                                        .padding(.vertical, 4)
                                        .padding(.horizontal, 1)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            toggleBit(at: index, bitIndex: bit)
                                        }
                                    let mostSignificantBit = totalNumberOfDigits * 4 - 1
                                    let bitLabelIndex = mostSignificantBit - (index * 4 + bit)
                                    let defaultBitLabel = bitLabelIndex % 4 == 0 || bitLabelIndex == mostSignificantBit ? bitLabelIndex.description : " "
                                    Text(bitIndicatorLabel?[bitLabelIndex] ?? defaultBitLabel)
                                        .font(.system(
                                            size: max(10, 0.092 * size),
                                            design: .monospaced)
                                        )
                                        .lineLimit(1)
                                }
                            }
                        }
                        .opacity(bitIndicatorControl == .hide ? 0 : 1)
                    }
                }
            }
        }
        .font(.custom("DSEG7Classic-Regular", size: size))
        .padding(.top, 4)
        .padding(.horizontal, -5)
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
        /// ignore tapped empty digit if not immediately left of tapped one
        if digitIndex < emptyDigits - 1 {
            return
        }
        /// if tapped digit is empty, insert new character left...
        if digitIndex == emptyDigits - 1 {
            digits = newCharacter + digits
        /// ...otherwise replace character in string
        } else {
            var currentDigits = Array(digits)
            currentDigits[digitIndex - emptyDigits] = Character(newCharacter)
            digits = String(currentDigits)
        }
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
}

#Preview {
    @Previewable
    @State var digits = "0"

    VStack(spacing: 30) {
        CompoundDisplay<UInt16>(digits: $digits, size: 96)
    }
    .padding()
    .overlay(RoundedRectangle(cornerRadius: 10)
        .stroke()
    )
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
