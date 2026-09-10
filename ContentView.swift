import SwiftUI

import Free86

struct ContentView: View {
    @Environment(Processor.self) var processor

    @State var upper: DWord = 0
    @State var lower: DWord = 0

    @State var memory: MemoryIO<DWord> = .init(capacity: DWord(16 * 1024 * 1024))
    @State var address = 0

    @State var register: Register.Name?

    @State var registersHeight: CGFloat = 0
    var registersOffset: CGFloat {
        -registersHeight + registersHeight * thisVisibleFraction
    }
    @State var thisVisibleFraction: CGFloat = 0  // 0: hidden, 1: visible
    @State var pastVisibleFraction: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            VStack {
                VStack(spacing: 0) {
                    Registers(selected: $register)
                }
                .background {
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                withAnimation(.default.delay(1)) {
                                    registersHeight = geometry.size.height
                                }
                            }
                    }
                }
                Inspector(
                    upper: $upper,
                    lower: $lower
                )
                Memory(
                    memory: memory,
                    address: address
                )
            }
            .frame(height: geometry.size.height - registersOffset)
            .offset(y: registersOffset)
            .gesture(moveRegisters)
        }
        .clipped(antialiased: true)
        .onChange(of: register) { _, newValue in
            guard let register = newValue else { return }
            lower = processor.register[register]
        }
    }

    private var moveRegisters: some Gesture {
        DragGesture()
            .onChanged { value in
                thisVisibleFraction = pastVisibleFraction + value.translation.height / registersHeight
            }
            .onEnded { value in
                withAnimation(.spring(response: 0.32)) {
                    if thisVisibleFraction > 1 {
                        thisVisibleFraction = 1
                    } else if thisVisibleFraction < 0 {
                        thisVisibleFraction = 0
                    }
                }
                pastVisibleFraction = thisVisibleFraction
            }
    }
}
