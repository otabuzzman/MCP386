import SwiftUI

struct DSEG7CompoundDigit: View {
    @Binding var value: Int
    var size: Double
    
    private var binaryDigitWidth: Double {
        "8".width(withFont: UIFont(name: "DSEG7Classic-Regular", size: size)!)
    }
    
    var body: some View {
        VStack {
            DSEG7HexadecimalDigit(value: $value, size: size)
            BinaryDigit(value: $value, width: binaryDigitWidth)
        }
    }
}

extension String {
    func width(withFont font: UIFont) -> CGFloat {
        let attr = [NSAttributedString.Key.font: font]
        let size = self.size(withAttributes: attr)
        return size.width
    }
}

#Preview("DSEG7CompoundDigit") {
    @Previewable
    @State var value: Int = 2

    DSEG7CompoundDigit(value: $value, size: 96)
}
