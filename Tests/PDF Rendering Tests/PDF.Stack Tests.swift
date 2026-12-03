import Layout
import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.Stack Tests` {

    @Test
    func `Creates vertical stack with builder`() {
        let stack = ISO.`32000`.Stack(.vertical, spacing: 10) {
            ISO.`32000`.Text("Line 1")
            ISO.`32000`.Text("Line 2")
        }

        #expect(stack.spacing == 10)
    }

    @Test
    func `Default axis is vertical`() {
        let stack = ISO.`32000`.Stack {
            ISO.`32000`.Text("Line")
        }

        #expect(stack.spacing == 0)
        #expect(stack.axis == .vertical)
    }

    @Test
    func `Vertical renders all children`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let stack = ISO.`32000`.Stack {
            ISO.`32000`.Text("Line 1")
            ISO.`32000`.Text("Line 2")
            ISO.`32000`.Text("Line 3")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Applies spacing between children`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter,
            fontSize: 12,
            lineHeight: 1.0
        )

        let stack = ISO.`32000`.Stack(.vertical, spacing: 20) {
            ISO.`32000`.Text("Line 1")
            ISO.`32000`.Text("Line 2")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 116)
    }

    @Test
    func `No spacing after last child`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter,
            fontSize: 12,
            lineHeight: 1.0
        )

        let stack = ISO.`32000`.Stack(.vertical, spacing: 100) {
            ISO.`32000`.Text("Only one")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 84)
    }

    @Test
    func `Stack type resolves correctly`() {
        let _: ISO.`32000`.Stack<ISO.`32000`.Text> = ISO.`32000`.Stack { ISO.`32000`.Text("Test") }
        #expect(Bool(true))
    }

    @Test
    func `Creates horizontal stack with builder`() {
        let stack = ISO.`32000`.Stack(.horizontal, spacing: 10) {
            ISO.`32000`.Text("A")
            ISO.`32000`.Text("B")
        }

        #expect(stack.spacing == 10)
    }

    @Test
    func `Horizontal default spacing is zero`() {
        let stack = ISO.`32000`.Stack(.horizontal) {
            ISO.`32000`.Text("Item")
        }

        #expect(stack.spacing == 0)
    }

    @Test
    func `Horizontal renders all children`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let stack = ISO.`32000`.Stack(.horizontal) {
            ISO.`32000`.Text("A")
            ISO.`32000`.Text("B")
            ISO.`32000`.Text("C")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Y advances by max child height`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter,
            fontSize: 12,
            lineHeight: 1.0
        )

        let stack = ISO.`32000`.Stack(.horizontal) {
            ISO.`32000`.Text("Short")
            ISO.`32000`.Text("Also Short")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 84)
    }

    @Test
    func `Horizontal stack type resolves correctly`() {
        let _: ISO.`32000`.Stack<ISO.`32000`.Text> = ISO.`32000`.Stack(.horizontal) { ISO.`32000`.Text("Test") }
        #expect(Bool(true))
    }

    @Test
    func `Vertical can contain horizontal`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let stack = ISO.`32000`.Stack {
            ISO.`32000`.Stack(.horizontal) {
                ISO.`32000`.Text("Left")
                ISO.`32000`.Text("Right")
            }
            ISO.`32000`.Text("Below")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Horizontal can contain vertical`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let stack = ISO.`32000`.Stack(.horizontal) {
            ISO.`32000`.Stack {
                ISO.`32000`.Text("Top")
                ISO.`32000`.Text("Bottom")
            }
            ISO.`32000`.Text("Side")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }
}
