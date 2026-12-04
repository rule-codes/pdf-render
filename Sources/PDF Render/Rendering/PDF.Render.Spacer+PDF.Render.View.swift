public import ISO_32000

extension PDF.Render {

    public struct Spacer: PDF.Render.View, Sendable {

        public var height: ISO.`32000`.UserSpace.Height

        public init(_ height: ISO.`32000`.UserSpace.Height) {
            self.height = height
        }
    }
}

extension PDF.Render.Spacer {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
        context.advance(view.height)

    }
}
