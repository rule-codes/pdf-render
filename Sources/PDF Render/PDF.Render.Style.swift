public import Direction
import Geometry
public import ISO_32000
public import Layout

extension PDF.Render {

    public struct Style: Sendable, Equatable {
        public var font: ISO.`32000`.Font
        public var size: ISO.`32000`.UserSpace.Size<1>
        public var color: ISO.`32000`.Color
        public var leading: Scale<1, Double>
        public var markup: ISO.`32000`.Annotation.Text.Markup.Kind?
        public var rise: ISO.`32000`.UserSpace.Height
        public var alignment: Direction::Direction.Horizontal.Alignment

        public init(
            font: ISO.`32000`.Font,
            size: ISO.`32000`.UserSpace.Size<1>,
            color: ISO.`32000`.Color,
            leading: Scale<1, Double>,
            markup: ISO.`32000`.Annotation.Text.Markup.Kind? = nil,
            rise: ISO.`32000`.UserSpace.Height = .quantized(0),
            alignment: Direction::Direction.Horizontal.Alignment = .leading
        ) {
            self.font = font
            self.size = size
            self.color = color
            self.leading = leading
            self.markup = markup
            self.rise = rise
            self.alignment = alignment
        }
    }
}

extension PDF.Render.Style {

    public var line: Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Line.Box {
        .init(
            ascender: font.metrics.ascender(atSize: size),
            descender: (-font.metrics.descender(atSize: size)),
            height: size.height * leading
        )
    }
}
