public import ISO_32000

extension ISO.`32000` {

    public struct Spacer: ISO.`32000`.View, Sendable {

        public var height: ISO.`32000`.UserSpace.Height

        public init(_ height: ISO.`32000`.UserSpace.Height) {
            self.height = height
        }
    }
}

extension ISO.`32000`.Spacer {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        context.advance(view.height)

    }
}
