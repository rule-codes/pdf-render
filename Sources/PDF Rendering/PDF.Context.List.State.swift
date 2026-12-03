import ISO_32000

extension ISO.`32000`.Context.List {

    public struct State: Sendable {

        public var stack: [(type: Kind, currentIndex: Int)] = []

        public var marker: (marker: Marker, x: ISO.`32000`.UserSpace.X)?
        public init() {}
    }
}

extension ISO.`32000`.Context.List.State {

    public var depth: Int { stack.count }
}
