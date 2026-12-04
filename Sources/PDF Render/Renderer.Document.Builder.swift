public import Renderer
public import Renderer_Document

extension Renderer.Document.Builder {

    public static func buildBlock() -> Renderer.Document.Empty {
        Renderer.Document.Empty()
    }
}
