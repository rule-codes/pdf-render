public import PDF_Standard
public import Renderer
public import Renderer_Document

extension Renderer.Document.Conditional: PDF.View where First: PDF.View, Second: PDF.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout PDF.Context) throws(PDF.Context.Text.Error) {
        switch view {
        case .first(let first):
            try First._render(first, context: &context)

        case .second(let second):
            try Second._render(second, context: &context)
        }
    }
}
