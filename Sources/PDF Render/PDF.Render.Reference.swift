import ISO_32000
public import Ordinal

extension PDF.Render {

    public struct Reference: Sendable, Equatable {

        public let anchor: String

        public let page: Ordinal

        public let bounds: ISO.`32000`.UserSpace.Rectangle

        public init(anchor: String, page: Ordinal, bounds: ISO.`32000`.UserSpace.Rectangle) {
            self.anchor = anchor
            self.page = page
            self.bounds = bounds
        }
    }
}
