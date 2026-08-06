import SwiftUI

struct ContentView: View {
    @State var hexDigits = ""
    
    var body: some View {
        VStack(spacing: 30) {
            SevenSegmentDisplay<UInt16>(digits: $hexDigits, numberSystem: .hexadecimal)
            Text("\(Int(hexDigits, radix: 16) ?? 0)")
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
