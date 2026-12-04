import ISO_32000

extension PDF.Render.Text {

    public struct State: Sendable, Equatable {

        internal var blockOpen: Bool = false

        internal var font: ISO.`32000`.Font? = nil

        internal var size: ISO.`32000`.UserSpace.Size<1>? = nil

        internal var color: ISO.`32000`.Color? = nil

        internal var position: ISO.`32000`.UserSpace.Coordinate? = nil
        public init() {}
    }
}
