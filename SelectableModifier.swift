import SwiftUI

import Free86

extension DWord: Identifiable {
    public var id: Self { self }
}

struct SelectableModifier<T: Identifiable & Equatable>: ViewModifier {
    let value: T
    let selected: Binding<T?>
    var action: ((T?, T?) -> Void)?
    
    func body(content: Content) -> some View {
        content
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(selected.wrappedValue?.id == value.id ? Color.accentColor : Color.clear)
            )
            .onTapGesture {
                let oldValue = selected.wrappedValue
                let newValue = selected.wrappedValue?.id == value.id ? nil : value
                action?(oldValue, newValue)
                withAnimation {
                    selected.wrappedValue = newValue
                }
            }
    }
}

extension View {
    func selectable<T>(value: T, selected: Binding<T?>) -> some View where T: Identifiable & Equatable {
        self.modifier(SelectableModifier(value: value, selected: selected))
    }
}
