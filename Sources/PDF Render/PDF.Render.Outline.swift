public import Cardinal
public import IEC_61966
extension PDF.Render {

    public struct Outline: Sendable {

        /// How many levels of the outline a viewer shows expanded.
        public var open: Cardinal

        public var color: IEC.`61966`.SRGB?

        public var flags: ISO.`32000`.Outline.ItemOptions

        public init(
            open: Cardinal = 1,
            color: IEC.`61966`.SRGB? = nil,
            flags: ISO.`32000`.Outline.ItemOptions = []
        ) {
            self.open = open
            self.color = color
            self.flags = flags
        }
    }
}
