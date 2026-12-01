import PDF_Rendering_Test_Support
import PDF_Standard
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.View Tests` {

    @Test
    func `Custom view delegates to body`() throws {
        struct TwoLines: PDF.View {
            var body: some PDF.View {
                PDF.Stack {
                    PDF.Text("Line 1")
                    PDF.Text("Line 2")
                }
            }
        }

        var context = PDF.Context(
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
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let view = PDF.Text("Hello, World!")
        try PDF.Text._render(view, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }
}

@Suite
struct `PDF.Builder Tests` {

    @Test
    func `Builds single view`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let stack = PDF.Stack {
            PDF.Text("Single")
        }

        try PDF.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Builds multiple views`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let stack = PDF.Stack {
            PDF.Text("One")
            PDF.Text("Two")
            PDF.Text("Three")
        }

        try PDF.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly > 72)
        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Handles optional views`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let includeOptional = true

        let stack = PDF.Stack {
            PDF.Text("Always")
            if includeOptional {
                PDF.Text("Sometimes")
            }
        }

        try PDF.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Handles missing optional views`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let includeOptional = false

        let stack = PDF.Stack {
            PDF.Text("Always")
            if includeOptional {
                PDF.Text("Sometimes")
            }
        }

        try PDF.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Handles if-else`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let useFirst = true

        let stack1 = PDF.Stack {
            if useFirst {
                PDF.Text("First")
            } else {
                PDF.Text("Second")
            }
        }

        try PDF.Stack._render(stack1, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Handles for loops`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let items = ["A", "B", "C", "D", "E"]

        let stack = PDF.Stack {
            for item in items {
                PDF.Text(item)
            }
        }

        try PDF.Stack._render(stack, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }
}
