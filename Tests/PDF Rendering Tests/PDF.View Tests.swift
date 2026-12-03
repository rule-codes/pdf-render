import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.View Tests` {

    @Test
    func `Custom view delegates to body`() throws {
        struct TwoLines: ISO.`32000`.View {
            var body: some ISO.`32000`.View {
                ISO.`32000`.Stack {
                    ISO.`32000`.Text("Line 1")
                    ISO.`32000`.Text("Line 2")
                }
            }
        }

        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let view = TwoLines()
        try TwoLines._render(view, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Views emit to context content stream`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let view = ISO.`32000`.Text("Hello, World!")
        try ISO.`32000`.Text._render(view, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }
}

@Suite
struct `PDF.Builder Tests` {

    @Test
    func `Builds single view`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let stack = ISO.`32000`.Stack {
            ISO.`32000`.Text("Single")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Builds multiple views`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let stack = ISO.`32000`.Stack {
            ISO.`32000`.Text("One")
            ISO.`32000`.Text("Two")
            ISO.`32000`.Text("Three")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly > 72)
        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Handles optional views`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let includeOptional = true

        let stack = ISO.`32000`.Stack {
            ISO.`32000`.Text("Always")
            if includeOptional {
                ISO.`32000`.Text("Sometimes")
            }
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Handles missing optional views`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let includeOptional = false

        let stack = ISO.`32000`.Stack {
            ISO.`32000`.Text("Always")
            if includeOptional {
                ISO.`32000`.Text("Sometimes")
            }
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Handles if-else`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let useFirst = true

        let stack1 = ISO.`32000`.Stack {
            if useFirst {
                ISO.`32000`.Text("First")
            } else {
                ISO.`32000`.Text("Second")
            }
        }

        try ISO.`32000`.Stack._render(stack1, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Handles for loops`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let items = ["A", "B", "C", "D", "E"]

        let stack = ISO.`32000`.Stack {
            for item in items {
                ISO.`32000`.Text(item)
            }
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }
}
