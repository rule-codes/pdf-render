public import PDF_Standard

extension PDF {

    public protocol View {
        associatedtype Content: PDF.View

        @PDF.Builder var body: Content { get }

        static func _render(_ view: Self, context: inout PDF.Context) throws(PDF.Context.Text.Error)
    }
}

extension PDF.View where Content: PDF.View {

    @inlinable
    @_disfavoredOverload
    public static func _render(_ view: Self, context: inout PDF.Context) throws(PDF.Context.Text.Error) {
        try Content._render(view.body, context: &context)
    }
}

extension PDF.View where Content == Never {

    static var unrendered: Never {
        // swift-linter:disable:next fatal error outside tests
        // REASON: The only statement of a property of type Never, which the rule exempts since rule-codes/Issues#271; the linter CI runs predates that.
        fatalError("A view whose Content is Never has no body; rendering is performed by _render")
    }
}

extension PDF.View {

    public func render(context: inout PDF.Context) throws(PDF.Context.Text.Error) {
        try Self._render(self, context: &context)
    }
}
