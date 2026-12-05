import ISO_32000
import ISO_32000_3_Terms_and_definitions
import Layout
import Space
import Testing

@testable import PDF_Render

@Suite
struct `PDF.View Tests` {

    @Test
    func `Custom view delegates to body`() throws {
        struct TwoLines: PDF.Render.View {
            var body: some PDF.Render.View {
                Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
                    ISO.`32000`.Text("Line 1")
                    ISO.`32000`.Text("Line 2")
                }
            }
        }

        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let view = TwoLines()
        try TwoLines._render(view, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Views emit to context content stream`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let view = ISO.`32000`.Text("Hello, World!")
        try ISO.`32000`.Text._render(view, context: &context)

        #expect(!context.stream.data.isEmpty)
    }
}

@Suite
struct `PDF.Builder Tests` {

    @Test
    func `Builds single view`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            ISO.`32000`.Text("Single")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Builds multiple views`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            ISO.`32000`.Text("One")
            ISO.`32000`.Text("Two")
            ISO.`32000`.Text("Three")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly > 72)
        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Handles optional views`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let includeOptional = true

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            ISO.`32000`.Text("Always")
            if includeOptional {
                ISO.`32000`.Text("Sometimes")
            }
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Handles missing optional views`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let includeOptional = false

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            ISO.`32000`.Text("Always")
            if includeOptional {
                ISO.`32000`.Text("Sometimes")
            }
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Handles if-else`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let useFirst = true

        let stack1 = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            if useFirst {
                ISO.`32000`.Text("First")
            } else {
                ISO.`32000`.Text("Second")
            }
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack1, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Handles for loops`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let items = ["A", "B", "C", "D", "E"]

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            for item in items {
                ISO.`32000`.Text(item)
            }
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(!context.stream.data.isEmpty)
    }
}
