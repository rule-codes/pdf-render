extension PDF.Render {

    public struct Rectangle: Sendable, Hashable {

        public var rect: ISO.`32000`.UserSpace.Rectangle

        public var fill: ISO.`32000`.Color?

        public var stroke: PDF.Render.Stroke?

        public init(
            _ rect: ISO.`32000`.UserSpace.Rectangle,
            fill: ISO.`32000`.Color? = nil,
            stroke: PDF.Render.Stroke? = nil
        ) {
            self.rect = rect
            self.fill = fill
            self.stroke = stroke
        }

        public init(
            x: ISO.`32000`.UserSpace.X = .quantized(0),
            y: ISO.`32000`.UserSpace.Y = .quantized(0),
            width: ISO.`32000`.UserSpace.Width,
            height: ISO.`32000`.UserSpace.Height,
            fill: ISO.`32000`.Color? = nil,
            stroke: PDF.Render.Stroke? = nil
        ) {
            self.rect = ISO.`32000`.UserSpace.Rectangle(
                x: x,
                y: y,
                width: width,
                height: height
            )
            self.fill = fill
            self.stroke = stroke
        }
    }
}

extension ISO.`32000`.UserSpace.Rectangle {

    public func filled(_ color: ISO.`32000`.Color) -> PDF.Render.Rectangle {
        PDF.Render.Rectangle(self, fill: color)
    }

    public func stroked(_ color: ISO.`32000`.Color, width: ISO.`32000`.UserSpace.Width = .quantized(1)) -> PDF.Render.Rectangle {
        PDF.Render.Rectangle(self, stroke: .init(color, width: width))
    }

    public func styled(
        fill: ISO.`32000`.Color? = nil,
        stroke: PDF.Render.Stroke? = nil
    ) -> PDF.Render.Rectangle {
        PDF.Render.Rectangle(self, fill: fill, stroke: stroke)
    }
}
