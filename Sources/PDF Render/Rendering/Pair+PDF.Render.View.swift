public import Direction
public import ISO_32000
public import Layout
public import Pair

extension Pair: PDF.Render.View where First: PDF.Render.View, Second: PDF.Render.View {
    public typealias Content = Never

    public var body: Never { Self.unrendered }

    public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {

        if First.self == PDF.Render.Rectangle.self {
            try unsafe _renderRectangleContent(
                unsafeBitCast(view.first, to: PDF.Render.Rectangle.self),
                content: view.second,
                context: &context
            )
        } else {
            try _renderOverlay(view, context: &context)
        }
    }

    private static func _renderOverlay(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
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
        _ rect: PDF.Render.Rectangle,
        content: Second,
        context: inout PDF.Render
    ) throws(PDF.Render.Text.Error) {
        let startX = context.layout.box.llx
        let startY = context.layout.box.lly

        let rectWidth = rect.rect.width
        let rectHeight = rect.rect.height

        try PDF.Render.Rectangle._render(rect, context: &context)

        let font = context.style.font
        let size = context.style.size
        let ascender = font.metrics.ascender(atSize: size)
        let capHeight = font.metrics.capHeight(atSize: size)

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

extension Pair where First == PDF.Render.Rectangle, Second: PDF.Render.View {

    public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
        try view.render(padding: 4, verticalAlignment: .center, context: &context)
    }

    public func render(
        padding: ISO.`32000`.UserSpace.Size<1> = 4,
        verticalAlignment: Direction::Direction.Vertical.Alignment = .center,
        context: inout PDF.Render
    ) throws(PDF.Render.Text.Error) {
        let startX = context.layout.box.llx
        let startY = context.layout.box.lly

        let rectWidth = first.rect.width
        let rectHeight = first.rect.height

        try PDF.Render.Rectangle._render(first, context: &context)

        let font = context.style.font
        let size = context.style.size
        let ascender = font.metrics.ascender(atSize: size)
        let capHeight = font.metrics.capHeight(atSize: size)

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
