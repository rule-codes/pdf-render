import ISO_32000

extension PDF.Render {

    public struct Spacing: Sendable, Equatable {

        public var vertical: ISO.`32000`.UserSpace.Height?

        public var horizontal: ISO.`32000`.UserSpace.Width?
        public init() {}
    }
}

extension PDF.Render.Spacing {

    public var isHorizontal: Bool { horizontal != nil }
}
