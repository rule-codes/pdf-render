extension ISO.`32000`.Context.List {

    public enum Kind: Sendable {
        case unordered
        case ordered(startNumber: Int)
    }
}
