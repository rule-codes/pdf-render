public import ISO_32000
import Layout

extension PDF.Render {

    public struct Scope: Sendable {
        public let style: Style
        public let llx: ISO.`32000`.UserSpace.X
        public let preformatted: Bool
        public let nowrap: Bool
        // swift-linter:disable:next raw concept
        // REASON: a link's target as the document wrote it, an HTML href or a Markdown destination that may be relative or malformed, carried unparsed to where the PDF URI action is written; looked at RFC_3986.URI, whose parsing refuses such text and would silently drop the link.
        public let uri: String?
    }
}
