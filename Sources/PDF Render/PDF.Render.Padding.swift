import ISO_32000

extension PDF.Render {

    public struct Padding: Sendable, Equatable {
        public var top: ISO.`32000`.UserSpace.Height?
        public var right: ISO.`32000`.UserSpace.Width?
        public var bottom: ISO.`32000`.UserSpace.Height?
        public var left: ISO.`32000`.UserSpace.Width?
        public init() {}
    }
}
