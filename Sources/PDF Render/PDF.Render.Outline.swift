public import Cardinal
extension PDF.Render {

    public struct Outline: Sendable {

        /// How many levels of the outline a viewer shows expanded.
        public var open: Cardinal

        public var color: ISO.`32000`.DeviceRGB?

        public var flags: ISO.`32000`.Outline.ItemOptions

        public init(
            open: Cardinal = 1,
            color: ISO.`32000`.DeviceRGB? = nil,
            flags: ISO.`32000`.Outline.ItemOptions = []
        ) {
            self.open = open
            self.color = color
            self.flags = flags
        }
    }
}
