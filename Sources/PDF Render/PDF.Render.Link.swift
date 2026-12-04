import ISO_32000

extension PDF.Render {

    public struct Link: Sendable, Equatable {

        public var pending: [PDF.Render.Reference] = []

        internal var url: String?
        public init() {}
    }
}
