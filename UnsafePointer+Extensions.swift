/// https://developer.apple.com/forums/thread/72120?answerId=699159022#699159022h
extension UnsafePointer {
    func pointer<Property>(to property: KeyPath<Pointee, Property>) -> UnsafePointer<Property>? {
        guard
            let offset = MemoryLayout<Pointee>.offset(of: property)
        else { return nil }
        return (UnsafeRawPointer(self) + offset).assumingMemoryBound(to: Property.self)
    }
}
