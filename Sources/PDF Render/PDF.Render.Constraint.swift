import ISO_32000

extension PDF.Render {

    public struct Constraint: Sendable, Equatable {
        public var width: ISO.`32000`.UserSpace.Width?
        public var height: ISO.`32000`.UserSpace.Height?
        public init() {}
    }
}
