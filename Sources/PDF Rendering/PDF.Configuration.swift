extension ISO.`32000` {

    public struct Configuration: Sendable {

        public var paperSize: ISO.`32000`.UserSpace.Rectangle

        public var margins: ISO.`32000`.UserSpace.Insets

        public var defaultFont: ISO.`32000`.Font

        public var defaultFontSize: ISO.`32000`.UserSpace.Size<1>

        public var defaultColor: ISO.`32000`.Color

        public var lineHeight: Scale<1, Double>

        public var version: ISO.`32000`.Version

        public var info: ISO.`32000`.Document.Info?

        public var viewer: ISO.`32000`.Viewer

        public var outline: Outline

        public init(
            paperSize: ISO.`32000`.UserSpace.Rectangle = .a4,
            margins: ISO.`32000`.UserSpace.Insets = .init(all: 72),
            defaultFont: ISO.`32000`.Font = .times,
            defaultFontSize: ISO.`32000`.UserSpace.Size<1> = 12,
            defaultColor: ISO.`32000`.Color = .black,
            lineHeight: Scale<1, Double> = 1.2,
            version: ISO.`32000`.Version = .v1_7,
            info: ISO.`32000`.Document.Info? = nil,
            viewer: ISO.`32000`.Viewer = .init(),
            outline: Outline = .init()
        ) {
            self.paperSize = paperSize
            self.margins = margins
            self.defaultFont = defaultFont
            self.defaultFontSize = defaultFontSize
            self.defaultColor = defaultColor
            self.lineHeight = lineHeight
            self.version = version
            self.info = info
            self.viewer = viewer
            self.outline = outline
        }
    }
}

extension ISO.`32000`.Configuration {

    public var mediaBox: ISO.`32000`.UserSpace.Rectangle {
        paperSize
    }

    public var content: ISO.`32000`.UserSpace.Size<2> {
        .init(
            width: paperSize.width - ISO.`32000`.UserSpace.Width(_unchecked: margins.horizontal),
            height: paperSize.height - ISO.`32000`.UserSpace.Height(_unchecked: margins.vertical)
        )
    }
}
