import ISO_32000_Flate
public import ISO_32000

extension ISO.`32000`.Document {

    public init<View: ISO.`32000`.View>(
        configuration: ISO.`32000`.Configuration = .init(),
        @ISO.`32000`.Builder _ build: () -> View
    ) throws(ISO.`32000`.Context.Text.Error) {
        var context = ISO.`32000`.Context(configuration)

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
