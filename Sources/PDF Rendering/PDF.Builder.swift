public import ISO_32000
public import Renderer
public import Renderer_Document

public typealias BuilderRaw = Renderer.Document.Builder

extension ISO.`32000` {

    public typealias Builder = BuilderRaw
}

extension BuilderRaw {

    public static func buildBlock() -> Renderer.Document.Empty {
        Renderer.Document.Empty()
    }
}
