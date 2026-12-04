extension PDF.Render {

    public enum List: Sendable {
        case unordered
        case ordered(startNumber: Int)
    }
}
