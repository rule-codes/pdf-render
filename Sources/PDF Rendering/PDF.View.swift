public import ISO_32000

extension ISO.`32000` {

    public protocol View {
        associatedtype Content: ISO.`32000`.View

        @ISO.`32000`.Builder var body: Content { get }

        static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error)
    }
}

extension ISO.`32000`.View where Content: ISO.`32000`.View {

    @inlinable
    @_disfavoredOverload
    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        try Content._render(view.body, context: &context)
    }
}

extension ISO.`32000`.View where Content == Never {

    static var unrendered: Never {
        fatalError("A view whose Content is Never has no body; rendering is performed by _render")
    }
}

extension ISO.`32000`.View {

    public func render(context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        try Self._render(self, context: &context)
    }
}
