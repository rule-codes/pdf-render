public import ISO_32000

extension Optional: ISO.`32000`.View where Wrapped: ISO.`32000`.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        if let wrapped = view {
            try Wrapped._render(wrapped, context: &context)
        }
    }
}
