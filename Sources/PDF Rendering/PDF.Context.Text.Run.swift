import ASCII
public import Byte
public import ISO_32000

extension ISO.`32000`.Context.Text {

    public struct Run: Sendable {

        public let bytes: [Byte]

        public let font: ISO.`32000`.Font

        public let fontSize: ISO.`32000`.UserSpace.Size<1>

        public let color: ISO.`32000`.Color

        public let textDecoration: ISO.`32000`.Annotation.TextMarkup.Kind?

        public let verticalOffset: ISO.`32000`.UserSpace.Height

        // swift-linter:disable:next raw concept
        // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
        public let linkURL: String?

        public let internalLinkId: String?

        public init(
            bytes: [Byte],
            font: ISO.`32000`.Font,
            fontSize: ISO.`32000`.UserSpace.Size<1>,
            color: ISO.`32000`.Color,
            textDecoration: ISO.`32000`.Annotation.TextMarkup.Kind? = .none,
            verticalOffset: ISO.`32000`.UserSpace.Height = .init(0),
            // swift-linter:disable:next raw concept
            // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
            linkURL: String? = nil,
            internalLinkId: String? = nil
        ) {
            self.bytes = bytes
            self.font = font
            self.fontSize = fontSize
            self.color = color
            self.textDecoration = textDecoration
            self.verticalOffset = verticalOffset
            self.linkURL = linkURL
            self.internalLinkId = internalLinkId
        }
    }
}

extension ISO.`32000`.Context.Text.Run {

    /// Creates a run from text; throws for characters that WinAnsi and the fallback map
    /// cannot hold.
    public init(
        encoding text: String,
        font: ISO.`32000`.Font,
        fontSize: ISO.`32000`.UserSpace.Size<1>,
        color: ISO.`32000`.Color,
        textDecoration: ISO.`32000`.Annotation.TextMarkup.Kind? = .none,
        verticalOffset: ISO.`32000`.UserSpace.Height = .init(0),
        // swift-linter:disable:next raw concept
        // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
        linkURL: String? = nil,
        internalLinkId: String? = nil
    ) throws(ISO.`32000`.Context.Text.Error) {
        var unencodable: [Unicode.Scalar] = []
        let parts = Self.segments(of: text, symbols: false, unencodable: &unencodable)
        guard unencodable.isEmpty else { throw .unencodable(unencodable) }
        self.init(
            bytes: parts.first?.bytes ?? [],
            font: font,
            fontSize: fontSize,
            color: color,
            textDecoration: textDecoration,
            verticalOffset: verticalOffset,
            linkURL: linkURL,
            internalLinkId: internalLinkId
        )
    }

    /// Splits text into WinAnsi and ZapfDingbats runs; throws for characters that WinAnsi,
    /// ZapfDingbats and the fallback map cannot hold.
    public static func runs(
        encoding text: String,
        font: ISO.`32000`.Font,
        fontSize: ISO.`32000`.UserSpace.Size<1>,
        color: ISO.`32000`.Color,
        textDecoration: ISO.`32000`.Annotation.TextMarkup.Kind? = .none,
        verticalOffset: ISO.`32000`.UserSpace.Height = .init(0),
        // swift-linter:disable:next raw concept
        // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
        linkURL: String? = nil,
        internalLinkId: String? = nil
    ) throws(ISO.`32000`.Context.Text.Error) -> [Self] {
        var unencodable: [Unicode.Scalar] = []
        let parts = Self.segments(of: text, symbols: true, unencodable: &unencodable)
        guard unencodable.isEmpty else { throw .unencodable(unencodable) }
        return parts.map { segment in
            Self(
                bytes: segment.bytes,
                font: segment.dingbats ? .zapfDingbats : font,
                fontSize: fontSize,
                color: color,
                textDecoration: textDecoration,
                verticalOffset: verticalOffset,
                linkURL: linkURL,
                internalLinkId: internalLinkId
            )
        }
    }
}

extension ISO.`32000`.Context.Text.Run {

    /// Encodes text as WinAnsi with control characters kept, then (with `symbols`)
    /// ZapfDingbats, then the fallback map; any other character is left out and recorded
    /// once in `unencodable`. Consecutive bytes of one font form a segment.
    private static func segments(
        of text: String,
        symbols: Bool,
        unencodable: inout [Unicode.Scalar]
    ) -> [(bytes: [Byte], dingbats: Bool)] {
        var segments: [(bytes: [Byte], dingbats: Bool)] = []

        func append(_ bytes: [Byte], dingbats: Bool) {
            if let last = segments.indices.last, segments[last].dingbats == dingbats {
                segments[last].bytes.append(contentsOf: bytes)
            } else {
                segments.append((bytes, dingbats))
            }
        }

        for scalar in text.unicodeScalars {
            let value = scalar.value

            if value < 0x20 {
                append([Byte(UInt8(value))], dingbats: false)
            } else if let byte = ISO.`32000`.WinAnsiEncoding.encode(scalar) {
                append([byte], dingbats: false)
            } else if symbols, let byte = ISO.`32000`.ZapfDingbatsEncoding.encode(scalar) {
                append([byte], dingbats: true)
            } else if let fallback = ISO.`32000`.unicodeFallbackMap[value] {
                append(fallback, dingbats: false)
            } else {
                if !unencodable.contains(scalar) {
                    unencodable.append(scalar)
                }
            }
        }

        return segments
    }
}
