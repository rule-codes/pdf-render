public import Direction
import Geometry
public import Layout
public import ISO_32000

extension ISO.`32000`.Context {

    public struct Style: Sendable, Equatable {

        public var font: ISO.`32000`.Font?

        public var fontSize: ISO.`32000`.UserSpace.Size<1>?

        public var color: ISO.`32000`.Color?

        public var lineHeight: Scale<1, Double>?

        public var textMarkup: ISO.`32000`.Annotation.TextMarkup.Kind?

        public var verticalOffset: ISO.`32000`.UserSpace.Height?

        public var textAlign: Horizontal.Alignment?

        public init(
            font: ISO.`32000`.Font? = nil,
            fontSize: ISO.`32000`.UserSpace.Size<1>? = nil,
            color: ISO.`32000`.Color? = nil,
            lineHeight: Scale<1, Double>? = nil,
            textMarkup: ISO.`32000`.Annotation.TextMarkup.Kind? = nil,
            verticalOffset: ISO.`32000`.UserSpace.Height? = nil,
            textAlign: Horizontal.Alignment? = nil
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

extension ISO.`32000`.Context.Style {

    public static let empty = ISO.`32000`.Context.Style()

    public static let `default` = ISO.`32000`.Context.Style(
        font: .helvetica,
        fontSize: 12,
        color: .black,
        lineHeight: 1.2,
        textMarkup: nil,
        verticalOffset: .init(0),
        textAlign: .leading
    )
}

extension ISO.`32000`.Context.Style {

    public func combined(with other: ISO.`32000`.Context.Style) -> ISO.`32000`.Context.Style {
        ISO.`32000`.Context.Style(
            font: other.font ?? self.font,
            fontSize: other.fontSize ?? self.fontSize,
            color: other.color ?? self.color,
            lineHeight: other.lineHeight ?? self.lineHeight,
            textMarkup: other.textMarkup ?? self.textMarkup,
            verticalOffset: other.verticalOffset ?? self.verticalOffset,
            textAlign: other.textAlign ?? self.textAlign
        )
    }

    public static func combined(_ styles: [ISO.`32000`.Context.Style]) -> ISO.`32000`.Context.Style {
        styles.reduce(.empty) { $0.combined(with: $1) }
    }

    public static func combined(_ styles: ISO.`32000`.Context.Style...) -> ISO.`32000`.Context.Style {
        combined(styles)
    }
}

extension ISO.`32000`.Context.Style {

    @inlinable
    public func with(font: ISO.`32000`.Font) -> ISO.`32000`.Context.Style {
        var copy = self
        copy.font = font
        return copy
    }

    @inlinable
    public func with(fontSize: ISO.`32000`.UserSpace.Size<1>) -> ISO.`32000`.Context.Style {
        var copy = self
        copy.fontSize = fontSize
        return copy
    }

    @inlinable
    public func with(color: ISO.`32000`.Color) -> ISO.`32000`.Context.Style {
        var copy = self
        copy.color = color
        return copy
    }

    @inlinable
    public func with(lineHeight: Scale<1, Double>) -> ISO.`32000`.Context.Style {
        var copy = self
        copy.lineHeight = lineHeight
        return copy
    }

    @inlinable
    public func with(textMarkup: ISO.`32000`.Annotation.TextMarkup.Kind?) -> ISO.`32000`.Context.Style {
        var copy = self
        copy.textMarkup = textMarkup
        return copy
    }

    @inlinable
    public func with(verticalOffset: ISO.`32000`.UserSpace.Height) -> ISO.`32000`.Context.Style {
        var copy = self
        copy.verticalOffset = verticalOffset
        return copy
    }

    @inlinable
    public func with(textAlign: Horizontal.Alignment) -> ISO.`32000`.Context.Style {
        var copy = self
        copy.textAlign = textAlign
        return copy
    }
}

extension ISO.`32000`.Context.Style {

    public func resolved(
        against defaults: Resolved = .init(
            font: .helvetica,
            fontSize: 12,
            color: .black,
            lineHeight: 1.2,
            textMarkup: nil,
            verticalOffset: .init(0),
            textAlign: .leading
        )
    ) -> Resolved {
        Resolved(
            font: font ?? defaults.font,
            fontSize: fontSize ?? defaults.fontSize,
            color: color ?? defaults.color,
            lineHeight: lineHeight ?? defaults.lineHeight,
            textMarkup: textMarkup ?? defaults.textMarkup,
            verticalOffset: verticalOffset ?? defaults.verticalOffset,
            textAlign: textAlign ?? defaults.textAlign
        )
    }
}

extension ISO.`32000`.Context.Style {

    public init(_ resolved: Resolved) {
        self.init(
            font: resolved.font,
            fontSize: resolved.fontSize,
            color: resolved.color,
            lineHeight: resolved.lineHeight,
            textMarkup: resolved.textMarkup,
            verticalOffset: resolved.verticalOffset,
            textAlign: resolved.textAlign
        )
    }
}
