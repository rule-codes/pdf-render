extension ISO.`32000`.Configuration {

    public struct Outline: Sendable {

        public var openToLevel: Int

        public var color: ISO.`32000`.DeviceRGB?

        public var flags: ISO.`32000`.Outline.ItemOptions

        public init(
            openToLevel: Int = 1,
            color: ISO.`32000`.DeviceRGB? = nil,
            flags: ISO.`32000`.Outline.ItemOptions = []
        ) {
            self.openToLevel = openToLevel
            self.color = color
            self.flags = flags
        }
    }
}
