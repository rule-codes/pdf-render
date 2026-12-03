import ISO_32000

extension ISO.`32000`.Context {

    public struct Link: Sendable, Equatable {

        public var pending: [Pending] = []

        internal var url: String?
        public init() {}
    }
}
