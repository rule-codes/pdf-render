public import ISO_32000
import ISO_32000_Flate

extension ISO.`32000`.Document {

    public init<View: PDF.Render.View>(
        configuration: PDF.Render.Configuration = .init(),
        @Renderer.Document.Builder _ build: () -> View
    ) throws(PDF.Render.Text.Error) {
        var context = PDF.Render(configuration)

        let view = build()
        try View._render(view, context: &context)

        let viewer: ISO.`32000`.Viewer? =
            configuration.viewer == .init()
            ? nil
            : configuration.viewer

        self.init(
            version: configuration.version,
            info: configuration.info,
            pages: context.pages,
            viewer: viewer
        )
    }
}
