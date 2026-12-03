import ISO_32000

extension ISO.`32000`.Context {

    public struct Constraint: Sendable, Equatable {
        public var width: ISO.`32000`.UserSpace.Width?
        public var height: ISO.`32000`.UserSpace.Height?
        public init() {}
    }
}
