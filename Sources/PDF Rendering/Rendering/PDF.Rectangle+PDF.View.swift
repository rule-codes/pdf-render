public import ISO_32000

extension ISO.`32000`.Rectangle: ISO.`32000`.View {

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {

        context.page.ensure(height: view.rect.height)

        let renderRect = ISO.`32000`.UserSpace.Rectangle(
            x: context.layout.box.llx + (view.rect.llx - .zero),
            y: context.layout.box.lly + (view.rect.lly - .zero),
            width: view.rect.width,
            height: view.rect.height
        )

        context.emit.rectangle(
            renderRect,
            fill: view.fill,
            stroke: view.stroke
        )

        if context.spacing.isHorizontal {

            context.advance.x(view.rect.width)
            context.advance(view.rect.height)
        } else {

            context.advance(view.rect.height)
        }
    }
}
