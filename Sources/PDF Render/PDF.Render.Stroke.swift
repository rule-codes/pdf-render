extension PDF.Render {

    public struct Stroke: Sendable, Hashable {

        public var color: ISO.`32000`.Color

        public var width: ISO.`32000`.UserSpace.Width

        public init(_ color: ISO.`32000`.Color, width: ISO.`32000`.UserSpace.Width = .quantized(1)) {
            self.color = color
            self.width = width
        }
    }
}
