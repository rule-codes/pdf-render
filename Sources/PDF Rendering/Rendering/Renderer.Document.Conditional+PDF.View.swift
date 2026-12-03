public import ISO_32000
public import Renderer
public import Renderer_Document

extension Renderer.Document.Conditional: ISO.`32000`.View where First: ISO.`32000`.View, Second: ISO.`32000`.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        switch view {
        case .first(let first):
            try First._render(first, context: &context)

        case .second(let second):
            try Second._render(second, context: &context)
        }
    }
}
