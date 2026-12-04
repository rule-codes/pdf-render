import ISO_32000

extension PDF.Render {

    public protocol View {
        associatedtype Content: PDF.Render.View

        @Renderer.Document.Builder var body: Content { get }

        static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error)
    }
}

extension PDF.Render.View where Content: PDF.Render.View {

    @inlinable
    @_disfavoredOverload
    public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
        try Content._render(view.body, context: &context)
    }
}

extension PDF.Render.View where Content == Never {

    static var unrendered: Never {
        fatalError("A view whose Content is Never has no body; rendering is performed by _render")
    }
}

extension PDF.Render.View {

    public func render(context: inout PDF.Render) throws(PDF.Render.Text.Error) {
        try Self._render(self, context: &context)
    }
}
