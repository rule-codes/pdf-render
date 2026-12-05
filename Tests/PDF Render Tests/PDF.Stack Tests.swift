import ISO_32000
import ISO_32000_3_Terms_and_definitions
import Layout
import Space
import Testing

@testable import PDF_Render

@Suite
struct `PDF.Stack Tests` {

    @Test
    func `Creates vertical stack with builder`() {
        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.vertical, spacing: 10) {
            ISO.`32000`.Text("Line 1")
            ISO.`32000`.Text("Line 2")
        }

        #expect(stack.spacing == 10)
    }

    @Test
    func `Default axis is vertical`() {
        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            ISO.`32000`.Text("Line")
        }

        #expect(stack.spacing == 0)
        #expect(stack.axis == .vertical)
    }

    @Test
    func `Vertical renders all children`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            ISO.`32000`.Text("Line 1")
            ISO.`32000`.Text("Line 2")
            ISO.`32000`.Text("Line 3")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Applies spacing between children`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter,
            size: 12,
            leading: 1.0
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.vertical, spacing: 20) {
            ISO.`32000`.Text("Line 1")
            ISO.`32000`.Text("Line 2")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 116)
    }

    @Test
    func `No spacing after last child`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter,
            size: 12,
            leading: 1.0
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.vertical, spacing: 100) {
            ISO.`32000`.Text("Only one")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 84)
    }

    @Test
    func `Stack type resolves correctly`() {
        let _: Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack<ISO.`32000`.Text> = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack { ISO.`32000`.Text("Test") }
        #expect(Bool(true))
    }

    @Test
    func `Creates horizontal stack with builder`() {
        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.horizontal, spacing: 10) {
            ISO.`32000`.Text("A")
            ISO.`32000`.Text("B")
        }

        #expect(stack.spacing == 10)
    }

    @Test
    func `Horizontal default spacing is zero`() {
        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.horizontal) {
            ISO.`32000`.Text("Item")
        }

        #expect(stack.spacing == 0)
    }

    @Test
    func `Horizontal renders all children`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.horizontal) {
            ISO.`32000`.Text("A")
            ISO.`32000`.Text("B")
            ISO.`32000`.Text("C")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Y advances by max child height`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter,
            size: 12,
            leading: 1.0
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.horizontal) {
            ISO.`32000`.Text("Short")
            ISO.`32000`.Text("Also Short")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 84)
    }

    @Test
    func `Horizontal stack type resolves correctly`() {
        let _: Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack<ISO.`32000`.Text> = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.horizontal) { ISO.`32000`.Text("Test") }
        #expect(Bool(true))
    }

    @Test
    func `Vertical can contain horizontal`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.horizontal) {
                ISO.`32000`.Text("Left")
                ISO.`32000`.Text("Right")
            }
            ISO.`32000`.Text("Below")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Horizontal can contain vertical`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(.horizontal) {
            Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
                ISO.`32000`.Text("Top")
                ISO.`32000`.Text("Bottom")
            }
            ISO.`32000`.Text("Side")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(!context.stream.data.isEmpty)
    }
}
