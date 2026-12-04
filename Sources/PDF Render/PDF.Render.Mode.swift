extension PDF.Render {

    public struct Mode: Sendable, Equatable {

        public var preformatted: Bool = false

        public var nowrap: Bool = false

        public var measurement: Bool = false

        public var breaks: Int = 0
        public init() {}
    }
}
