public import ISO_32000

extension Array: ISO.`32000`.View where Element: ISO.`32000`.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        if context.spacing.isHorizontal {
            try _renderHorizontal(view, context: &context)
        } else {
            try _renderVertical(view, context: &context)
        }
    }

    private static func _renderVertical(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        for element in view {
            if let spacing = context.spacing.vertical,
                let lastY = context.lastY,
                context.layout.box.lly > lastY
            {
                context.advance(spacing)
            }

            let yBefore = context.layout.box.lly

            try Element._render(element, context: &context)

            if context.layout.box.lly > yBefore {
                context.lastY = yBefore
            }
        }
    }

    private static func _renderHorizontal(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        var rowStartY = try context.beginRow { context throws(ISO.`32000`.Context.Text.Error) in
            try _renderHorizontal(view, context: &context)
        }

        for element in view {
            try context.renderRowCell(startY: &rowStartY) { context throws(ISO.`32000`.Context.Text.Error) in
                try Element._render(element, context: &context)
            }
        }
    }
}
