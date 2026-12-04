public import Renderer
public import Renderer_Document

extension Renderer.Document.Conditional: PDF.Render.View where First: PDF.Render.View, Second: PDF.Render.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
        switch view {
        case .first(let first):
            try First._render(first, context: &context)

        case .second(let second):
            try Second._render(second, context: &context)
        }
    }
}
