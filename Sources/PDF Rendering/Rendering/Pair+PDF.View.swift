public import Direction
public import Layout
public import ISO_32000
public import Pair

extension Pair: ISO.`32000`.View where First: ISO.`32000`.View, Second: ISO.`32000`.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {

        if First.self == ISO.`32000`.Rectangle.self {
            try unsafe _renderRectangleContent(
                unsafeBitCast(view.first, to: ISO.`32000`.Rectangle.self),
                content: view.second,
                context: &context
            )
        } else {
            try _renderOverlay(view, context: &context)
        }
    }

    private static func _renderOverlay(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        let startX = context.layout.box.llx
        let startY = context.layout.box.lly

        try First._render(view.first, context: &context)
        let bgEndX = context.layout.box.llx
        let bgEndY = context.layout.box.lly

        context.layout.box.llx = startX
        context.layout.box.lly = startY

        try Second._render(view.second, context: &context)
        let fgEndX = context.layout.box.llx
        let fgEndY = context.layout.box.lly

        if context.spacing.isHorizontal {
            context.layout.box.llx = .max(bgEndX, fgEndX)
            context.layout.box.lly = .max(bgEndY, fgEndY)
        } else {
            context.layout.box.llx = startX
            context.layout.box.lly = .max(bgEndY, fgEndY)
        }
    }

    private static func _renderRectangleContent(
        _ rect: ISO.`32000`.Rectangle,
        content: Second,
        context: inout ISO.`32000`.Context
    ) throws(ISO.`32000`.Context.Text.Error) {
        let startX = context.layout.box.llx
        let startY = context.layout.box.lly

        let rectWidth = rect.rect.width
        let rectHeight = rect.rect.height

        try ISO.`32000`.Rectangle._render(rect, context: &context)

        let font = context.style.font
        let fontSize = context.style.fontSize
        let ascender = font.metrics.ascender(atSize: fontSize)
        let capHeight = font.metrics.capHeight(atSize: fontSize)

        let padding: ISO.`32000`.UserSpace.Size<1> = 4

        let baselineFromTop = (rectHeight + capHeight) / 2
        let contentY = startY + baselineFromTop - ascender

        context.layout.box.llx = startX + padding.width
        context.layout.box.lly = contentY

        try Second._render(content, context: &context)

        if context.spacing.isHorizontal {
            context.layout.box.llx = startX + rectWidth
            context.layout.box.lly = startY + rectHeight
        } else {
            context.layout.box.llx = startX
            context.layout.box.lly = startY + rectHeight
        }
    }
}

extension Pair where First == ISO.`32000`.Rectangle, Second: ISO.`32000`.View {

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        try view.render(padding: 4, verticalAlignment: .center, context: &context)
    }

    public func render(
        padding: ISO.`32000`.UserSpace.Size<1> = 4,
        verticalAlignment: Vertical.Alignment = .center,
        context: inout ISO.`32000`.Context
    ) throws(ISO.`32000`.Context.Text.Error) {
        let startX = context.layout.box.llx
        let startY = context.layout.box.lly

        let rectWidth = first.rect.width
        let rectHeight = first.rect.height

        try ISO.`32000`.Rectangle._render(first, context: &context)

        let font = context.style.font
        let fontSize = context.style.fontSize
        let ascender = font.metrics.ascender(atSize: fontSize)
        let capHeight = font.metrics.capHeight(atSize: fontSize)

        let contentY: ISO.`32000`.UserSpace.Y
        switch verticalAlignment {
        case .top:
            contentY = startY + padding.height + capHeight - ascender

        case .center:
            let baselineFromTop = (rectHeight + capHeight) / 2
            contentY = startY + baselineFromTop - ascender

        case .bottom, .baseline:
            contentY = startY + rectHeight - padding.height - ascender
        }

        context.layout.box.llx = startX + padding.width
        context.layout.box.lly = contentY

        try Second._render(second, context: &context)

        if context.spacing.isHorizontal {
            context.layout.box.llx = startX + rectWidth
            context.layout.box.lly = startY + rectHeight
        } else {
            context.layout.box.llx = startX
            context.layout.box.lly = startY + rectHeight
        }
    }
}
