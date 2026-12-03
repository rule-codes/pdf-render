import ISO_32000

extension ISO.`32000`.Context {

    public struct Spacing: Sendable, Equatable {

        public var vertical: ISO.`32000`.UserSpace.Height?

        public var horizontal: ISO.`32000`.UserSpace.Width?
        public init() {}
    }
}

extension ISO.`32000`.Context.Spacing {

    public var isHorizontal: Bool { horizontal != nil }
}
