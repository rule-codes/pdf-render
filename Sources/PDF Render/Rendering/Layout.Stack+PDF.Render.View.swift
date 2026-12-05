public import Axis
import Geometry
public import ISO_32000
import ISO_32000_3_Terms_and_definitions
public import Layout
import Space

extension Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack: PDF.Render.View where Content: PDF.Render.View {
    public var body: some PDF.Render.View {
        content
    }

    public static func _render(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {
        if view.axis == .primary {
            try _renderHorizontal(view, context: &context)
        } else {
            try _renderVertical(view, context: &context)
        }
    }

    private static func _renderHorizontal(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {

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

    private static func _renderVertical(_ view: Self, context: inout PDF.Render) throws(PDF.Render.Text.Error) {

        let previousSpacing = context.spacing.vertical
        let previousLastY = context.lastY

        let height = view.spacing.height
        context.spacing.vertical = height > .quantized(0) ? height : nil
        context.lastY = nil

        try Content._render(view.content, context: &context)

        context.spacing.vertical = previousSpacing
        context.lastY = previousLastY
    }
}

extension Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack where Content: PDF.Render.View {

    public init(
        _ axis: Axis<2> = .vertical,
        spacing: Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Spacing = 0,
        @Renderer.Document.Builder _ build: () -> Content
    ) {
        self.init(axis: axis, spacing: spacing, alignment: .center, content: build())
    }
}
