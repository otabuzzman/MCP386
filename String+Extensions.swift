extension String {
    func filterNumCharacters(radix: Int) -> String {
        switch radix {
        case 2, 8, 10, 16:
            let allowed = String("0123456789ABCDEF".prefix(radix))
            return uppercased().filter { allowed.contains($0) }
        default:
            return ""
        }
    }
    func removeLeadingZeroes() -> String {
        replacingOccurrences(of: "^0+", with: "", options: .regularExpression)
    }
}
