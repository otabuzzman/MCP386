import SwiftUI

struct DSEG7Display<T>: View where T: FixedWidthInteger {
    var value: T
    var size: Double

    var body: some View {
        HStack(spacing: 0) {
            ForEach((0..<MemoryLayout<T>.size * 2).reversed(), id: \.self) { digit in
                DSEG7Digit(value: Int((value >> (4 * digit)) & 0xf), size: size)
            }
        }
    }
}

#Preview {
    DSEG7Display<UInt16>(value: 0x5a5a, size: 96)
}
