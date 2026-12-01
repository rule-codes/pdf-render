public import PDF_Standard

extension Optional: PDF.View where Wrapped: PDF.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout PDF.Context) throws(PDF.Context.Text.Error) {
        if let wrapped = view {
            try Wrapped._render(wrapped, context: &context)
        }
    }
}
