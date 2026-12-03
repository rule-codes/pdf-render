public import Direction
import Geometry
public import Layout
public import ISO_32000

extension ISO.`32000`.Context.Style {

    public struct Resolved: Sendable, Equatable {
        public var font: ISO.`32000`.Font
        public var fontSize: ISO.`32000`.UserSpace.Size<1>
        public var color: ISO.`32000`.Color
        public var lineHeight: Scale<1, Double>
        public var textMarkup: ISO.`32000`.Annotation.TextMarkup.Kind?
        public var verticalOffset: ISO.`32000`.UserSpace.Height
        public var textAlign: Horizontal.Alignment

        public init(
            font: ISO.`32000`.Font,
            fontSize: ISO.`32000`.UserSpace.Size<1>,
            color: ISO.`32000`.Color,
            lineHeight: Scale<1, Double>,
            textMarkup: ISO.`32000`.Annotation.TextMarkup.Kind? = nil,
            verticalOffset: ISO.`32000`.UserSpace.Height = .init(0),
            textAlign: Horizontal.Alignment = .leading
        ) {
            self.font = font
            self.fontSize = fontSize
            self.color = color
            self.lineHeight = lineHeight
            self.textMarkup = textMarkup
            self.verticalOffset = verticalOffset
            self.textAlign = textAlign
        }
    }
}

extension ISO.`32000`.Context.Style.Resolved {

    public var line: ISO.`32000`.Layout.Line.Box {
        .init(
            ascender: font.metrics.ascender(atSize: fontSize),
            descender: (-font.metrics.descender(atSize: fontSize)),
            height: fontSize.height * lineHeight
        )
    }
}
