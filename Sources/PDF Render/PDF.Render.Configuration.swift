extension PDF.Render {

    public struct Configuration: Sendable {

        public var paper: ISO.`32000`.UserSpace.Rectangle

        public var margins: ISO.`32000`.UserSpace.Insets

        /// The style of text that sets none of its own.
        public var text: PDF.Render.Style

        public var version: ISO.`32000`.Version

        public var info: ISO.`32000`.Document.Info?

        public var viewer: ISO.`32000`.Viewer

        public var outline: Outline

        public init(
            paper: ISO.`32000`.UserSpace.Rectangle = .a4,
            margins: ISO.`32000`.UserSpace.Insets = .init(all: 72),
            text: PDF.Render.Style = .init(font: .times, size: 12, color: .black, leading: 1.2),
            version: ISO.`32000`.Version = .v1_7,
            info: ISO.`32000`.Document.Info? = nil,
            viewer: ISO.`32000`.Viewer = .init(),
            outline: Outline = .init()
        ) {
            self.paper = paper
            self.margins = margins
            self.text = text
            self.version = version
            self.info = info
            self.viewer = viewer
            self.outline = outline
        }
    }
}

extension PDF.Render.Configuration {

    public var content: ISO.`32000`.UserSpace.Size<2> {
        .init(
            width: paper.width - ISO.`32000`.UserSpace.Width(_unchecked: margins.horizontal),
            height: paper.height - ISO.`32000`.UserSpace.Height(_unchecked: margins.vertical)
        )
    }
}
