import ISO_32000

extension PDF.Render {

    public struct Frame: Sendable, Equatable {

        public var box: ISO.`32000`.UserSpace.Rectangle

        internal var initial: ISO.`32000`.UserSpace.Rectangle

        internal var maxY: ISO.`32000`.UserSpace.Y
    }
}
