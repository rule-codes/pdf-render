public import Renderer
public import Renderer_Document

extension Renderer.Document.Empty: PDF.Render.View {
    public typealias Content = Never

    public static func _render(_ markup: Renderer.Document.Empty, context: inout PDF.Render) throws(PDF.Render.Text.Error) {

    }

    public var body: Never { Self.unrendered }
}
