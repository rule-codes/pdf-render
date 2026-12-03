public import ISO_32000
public import Renderer
public import Renderer_Document

extension Renderer.Document._Tuple: ISO.`32000`.View where repeat each Content: ISO.`32000`.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {

        if context.spacing.isHorizontal {
            try _renderHorizontal(view, context: &context)
        } else {
            try _renderVertical(view, context: &context)
        }
    }

    private static func _renderVertical(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        func render<T: ISO.`32000`.View>(_ element: T) throws(ISO.`32000`.Context.Text.Error) {

            if let spacing = context.spacing.vertical,
                let lastY = context.lastY,
                context.layout.box.lly > lastY
            {

                context.advance(spacing)
            }

            let yBefore = context.layout.box.lly

            try T._render(element, context: &context)

            if context.layout.box.lly > yBefore {
                context.lastY = yBefore
            }
        }
        repeat try render(each view.content)
    }

    private static func _renderHorizontal(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        var rowStartY = try context.beginRow { context throws(ISO.`32000`.Context.Text.Error) in
            try _renderHorizontal(view, context: &context)
        }

        func render<T: ISO.`32000`.View>(_ element: T) throws(ISO.`32000`.Context.Text.Error) {
            try context.renderRowCell(startY: &rowStartY) { context throws(ISO.`32000`.Context.Text.Error) in
                try T._render(element, context: &context)
            }
        }
        repeat try render(each view.content)
    }
}
