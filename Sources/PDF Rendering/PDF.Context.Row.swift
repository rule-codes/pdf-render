import ISO_32000

extension ISO.`32000`.Context {

    public struct Row: Sendable, Equatable {

        internal var lastX: ISO.`32000`.UserSpace.X?

        internal var startY: ISO.`32000`.UserSpace.Y?

        internal var maxY: ISO.`32000`.UserSpace.Y?
        public init() {}
    }
}
