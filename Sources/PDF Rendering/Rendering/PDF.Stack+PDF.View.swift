public import Axis
import Geometry
import ISO_32000_Shared
public import Layout
public import ISO_32000
import Space

public typealias LayoutRaw = Layout

extension ISO.`32000` {

    public typealias Layout = LayoutRaw<Double, ISO_32000_Shared::UserSpace>
}

extension ISO.`32000` {

    public typealias Stack<C> = ISO.`32000`.Layout.Stack<C>
}

extension LayoutRaw<Double, ISO_32000_Shared::UserSpace>.Stack: ISO.`32000`.View where Content: ISO.`32000`.View {
    public var body: some ISO.`32000`.View {
        content
    }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {
        if view.axis == .primary {
            try _renderHorizontal(view, context: &context)
        } else {
            try _renderVertical(view, context: &context)
        }
    }

    private static func _renderHorizontal(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {

        let previousSpacing = context.spacing
        let previousRow = context.row
        let startX = context.layout.box.llx
        let startY = context.layout.box.lly

        context.spacing.horizontal = view.spacing.width
        context.row.lastX = nil
        context.row.startY = startY
        context.row.maxY = startY

        try Content._render(view.content, context: &context)

        let maxY = context.row.maxY ?? startY
        context.layout.box.lly = maxY

        context.layout.box.llx = startX

        context.spacing = previousSpacing
        context.row = previousRow
    }

    private static func _renderVertical(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {

        let previousSpacing = context.spacing.vertical
        let previousLastY = context.lastY

        let height = view.spacing.height
        context.spacing.vertical = height > .init(0) ? height : nil
        context.lastY = nil

        try Content._render(view.content, context: &context)

        context.spacing.vertical = previousSpacing
        context.lastY = previousLastY
    }
}

extension LayoutRaw<Double, ISO_32000_Shared::UserSpace>.Stack where Content: ISO.`32000`.View {

    public init(
        _ axis: Axis<2> = .vertical,
        spacing: ISO.`32000`.Layout.Spacing = 0,
        @ISO.`32000`.Builder _ build: () -> Content
    ) {
        self.init(axis: axis, spacing: spacing, alignment: .center, content: build())
    }
}
