import ISO_32000

extension ISO.`32000`.Context.Text {

    public struct State: Sendable, Equatable {

        internal var blockOpen: Bool = false

        internal var font: ISO.`32000`.Font? = nil

        internal var fontSize: ISO.`32000`.UserSpace.Size<1>? = nil

        internal var color: ISO.`32000`.Color? = nil

        internal var position: ISO.`32000`.UserSpace.Coordinate? = nil
        public init() {}
    }
}
