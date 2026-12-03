import ISO_32000

extension ISO.`32000`.Context {

    public struct Layout: Sendable, Equatable {

        public var box: ISO.`32000`.UserSpace.Rectangle

        internal var initial: ISO.`32000`.UserSpace.Rectangle

        internal var maxY: ISO.`32000`.UserSpace.Y
    }
}
