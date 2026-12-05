public import ISO_32000

extension PDF.Render {

    public struct Divider: PDF.Render.View, Sendable {

        public var color: ISO.`32000`.Color

        public var thickness: ISO.`32000`.UserSpace.Size<1>

        public var padding: ISO.`32000`.UserSpace.Height

        public init(
            color: ISO.`32000`.Color = .gray50,
            thickness: ISO.`32000`.UserSpace.Size<1> = 0.5,
            padding: ISO.`32000`.UserSpace.Height = .quantized(6)
        ) {
            self.color = color
            self.thickness = thickness
            self.padding = padding
        }
    }
}

extension PDF.Render.Divider {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {

        context.page.ensure(height: view.padding + view.thickness.height + view.padding)

        context.advance(view.padding)

        let lineY = context.layout.box.lly
        let startX = context.layout.box.llx

        context.advance(view.thickness.height + view.padding)

        context.emit.line(
            from: ISO.`32000`.UserSpace.Coordinate(x: startX, y: lineY),
            to: ISO.`32000`.UserSpace.Coordinate(
                x: context.layout.box.llx + context.layout.box.width,
                y: lineY
            ),
            color: view.color,
            width: view.thickness.width
        )
    }
}
