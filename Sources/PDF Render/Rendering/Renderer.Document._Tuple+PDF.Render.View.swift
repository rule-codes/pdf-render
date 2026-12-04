public import Renderer
public import Renderer_Document

extension Renderer.Document._Tuple: PDF.Render.View where repeat each Content: PDF.Render.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {

        if context.spacing.isHorizontal {
            try _renderHorizontal(view, context: &context)
        } else {
            try _renderVertical(view, context: &context)
        }
    }

    private static func _renderVertical(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
        func render<T: PDF.Render.View>(_ element: T) throws(PDF.Render.Text.Error) {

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

    private static func _renderHorizontal(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
        var rowStartY = try context.beginRow { context throws(PDF.Render.Text.Error) in
            try _renderHorizontal(view, context: &context)
        }

        func render<T: PDF.Render.View>(_ element: T) throws(PDF.Render.Text.Error) {
            try context.renderRowCell(startY: &rowStartY) { context throws(PDF.Render.Text.Error) in
                try T._render(element, context: &context)
            }
        }
        repeat try render(each view.content)
    }
}
