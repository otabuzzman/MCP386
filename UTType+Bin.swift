import UniformTypeIdentifiers

extension UTType {
    static var bin: UTType {
        if let t = UTType(filenameExtension: "bin") {
            return t
        }
        return .data
    }
}
