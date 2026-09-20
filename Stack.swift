protocol Stack {
    var stack: [Any] { get set }

    func peek(_ element: PeekIndex) -> Any?
    mutating func push(_ element: Any)
    mutating func pop() -> Any
}

extension Stack {
    var count: Int { stack.count }

    func peek(_ element: PeekIndex = .last) -> Any? {
        let index = -1 + count + element.rawValue
        if (0..<count).contains(index) {
            return stack[index]
        }
        return nil
    }

    mutating public func push(_ element: Any) {
        stack.append(element)
    }

    @discardableResult
    mutating public func pop() -> Any {
        return stack.removeLast()
    }
}

enum PeekIndex: Int {
    case thirdToLast = -3
    case lastButTwo
    case lastButOne
    case last
}
