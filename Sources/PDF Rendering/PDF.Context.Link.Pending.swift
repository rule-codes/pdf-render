import ISO_32000

extension ISO.`32000`.Context.Link {

    public struct Pending: Sendable, Equatable {

        public let targetId: String

        public let pageNumber: Int

        public let bounds: ISO.`32000`.UserSpace.Rectangle

        public init(targetId: String, pageNumber: Int, bounds: ISO.`32000`.UserSpace.Rectangle) {
            self.targetId = targetId
            self.pageNumber = pageNumber
            self.bounds = bounds
        }
    }
}
