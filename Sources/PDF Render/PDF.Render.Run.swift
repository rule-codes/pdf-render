import ASCII
public import Byte
public import ISO_32000

extension PDF.Render {

    public struct Run: Sendable {

        public let bytes: [Byte]

        public let font: ISO.`32000`.Font

        public let size: ISO.`32000`.UserSpace.Size<1>

        public let color: ISO.`32000`.Color

        public let markup: ISO.`32000`.Annotation.Text.Markup.Kind?

        public let rise: ISO.`32000`.UserSpace.Height

        // swift-linter:disable:next raw concept
        // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
        public let uri: String?

        public let anchor: String?

        public init(
            bytes: [Byte],
            font: ISO.`32000`.Font,
            size: ISO.`32000`.UserSpace.Size<1>,
            color: ISO.`32000`.Color,
            markup: ISO.`32000`.Annotation.Text.Markup.Kind? = .none,
            rise: ISO.`32000`.UserSpace.Height = .quantized(0),
            // swift-linter:disable:next raw concept
            // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
            uri: String? = nil,
            anchor: String? = nil
        ) {
            self.bytes = bytes
            self.font = font
            self.size = size
            self.color = color
            self.markup = markup
            self.rise = rise
            self.uri = uri
            self.anchor = anchor
        }
    }
}

extension PDF.Render.Run {

    /// Creates a run from text; throws for characters that WinAnsi and the fallback map
    /// cannot hold.
    public init(
        encoding text: String,
        font: ISO.`32000`.Font,
        size: ISO.`32000`.UserSpace.Size<1>,
        color: ISO.`32000`.Color,
        markup: ISO.`32000`.Annotation.Text.Markup.Kind? = .none,
        rise: ISO.`32000`.UserSpace.Height = .quantized(0),
        // swift-linter:disable:next raw concept
        // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
        uri: String? = nil,
        anchor: String? = nil
    ) throws(PDF.Render.Text.Error) {
        var unencodable: [Unicode.Scalar] = []
        let parts = Self.segments(of: text, symbols: false, unencodable: &unencodable)
        guard unencodable.isEmpty else { throw .unencodable(unencodable) }
        self.init(
            bytes: parts.first?.bytes ?? [],
            font: font,
            size: size,
            color: color,
            markup: markup,
            rise: rise,
            uri: uri,
            anchor: anchor
        )
    }

    /// Splits text into WinAnsi and ZapfDingbats runs; throws for characters that WinAnsi,
    /// ZapfDingbats and the fallback map cannot hold.
    public static func runs(
        encoding text: String,
        font: ISO.`32000`.Font,
        size: ISO.`32000`.UserSpace.Size<1>,
        color: ISO.`32000`.Color,
        markup: ISO.`32000`.Annotation.Text.Markup.Kind? = .none,
        rise: ISO.`32000`.UserSpace.Height = .quantized(0),
        // swift-linter:disable:next raw concept
        // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
        uri: String? = nil,
        anchor: String? = nil
    ) throws(PDF.Render.Text.Error) -> [Self] {
        var unencodable: [Unicode.Scalar] = []
        let parts = Self.segments(of: text, symbols: true, unencodable: &unencodable)
        guard unencodable.isEmpty else { throw .unencodable(unencodable) }
        return parts.map { segment in
            Self(
                bytes: segment.bytes,
                font: segment.dingbats ? .zapfDingbats : font,
                size: size,
                color: color,
                markup: markup,
                rise: rise,
                uri: uri,
                anchor: anchor
            )
        }
    }
}

extension PDF.Render.Run {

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

        // swift-linter:disable:next string utf8 scanning
        // REASON: WinAnsiEncoding and the ZapfDingbats fallback map Unicode code points to bytes, ISO 32000-2 Annex D.2 Table D.2, so the scan is over scalars.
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
