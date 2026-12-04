import ISO_32000

extension PDF.Render.List {

    public struct State: Sendable {

        public var stack: [(type: PDF.Render.List, currentIndex: Int)] = []

        public var marker: (marker: PDF.Render.Marker, x: ISO.`32000`.UserSpace.X)?
        public init() {}
    }
}

extension PDF.Render.List.State {

    public var depth: Int { stack.count }
}
