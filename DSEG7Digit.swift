import SwiftUI

struct DSEG7Digit: View {
    var value: Int
    var size: Double

    var body: some View {
        ZStack {
            /// background digit with all segments off
            Text("8")
                .foregroundStyle(Color(.systemGray6))
            /// the actual digit
            Text("\("0123456789ABCDEF"[Int(value & 0xf)])")
                .foregroundStyle(Color.primary)
        }
        .font(.custom("DSEG7Classic-Regular", size: size))
    }
}

extension String {
    subscript(i: Int) -> String {
        return String(self[index(startIndex, offsetBy: i)])
    }
}

#Preview {
    DSEG7Digit(value: 94, size: 96)
}
