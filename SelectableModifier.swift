import SwiftUI

import Free86

extension DWord: Identifiable {
    public var id: Self { self }
}

struct SelectableModifier<T: Identifiable & Equatable>: ViewModifier {
    let value: T
    let selected: Binding<T?>
    var equality: (T, T?) -> Bool

    func body(content: Content) -> some View {
        content
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(equality(value, selected.wrappedValue) ? Color.accentColor : Color.clear)
            )
            .onTapGesture {
                let newValue = equality(value, selected.wrappedValue) ? nil : value
                withAnimation {
                    selected.wrappedValue = newValue
                }
            }
    }
}

extension View {
    func selectable<T>(value: T, selected: Binding<T?>, equality: @escaping (T, T?) -> Bool = { $0 == $1 }) -> some View where T: Identifiable & Equatable {
        self.modifier(SelectableModifier(value: value, selected: selected, equality: equality))
    }
}
