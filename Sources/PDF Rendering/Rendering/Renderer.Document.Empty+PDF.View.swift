public import ISO_32000
public import Renderer
public import Renderer_Document

extension Renderer.Document.Empty: ISO.`32000`.View {
    public typealias Content = Never

    public static func _render(_ markup: Renderer.Document.Empty, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {

    }

    public var body: Never { Self.unrendered }
}
