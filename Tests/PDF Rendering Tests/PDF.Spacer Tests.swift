import PDF_Rendering_Test_Support
import PDF_Standard
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.Spacer Tests` {

    @Test
    func `Creates spacer with height`() {
        let spacer = PDF.Spacer(50)
        #expect(spacer.height == 50)
    }

    @Test
    func `Creates zero-height spacer`() {
        let spacer = PDF.Spacer(0)
        #expect(spacer.height == 0)
    }

    @Test
    func `Does not add content to stream`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let spacer = PDF.Spacer(50)
        try PDF.Spacer._render(spacer, context: &context)

        #expect(context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Advances Y by specified height`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let spacer = PDF.Spacer(50)
        try PDF.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.lly == 122)
    }

    @Test
    func `Zero height does not advance Y`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let spacer = PDF.Spacer(0)
        try PDF.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.lly == 72)
    }

    @Test
    func `Does not affect X position`() throws {
        var context = PDF.Context(
            x: 100,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let spacer = PDF.Spacer(50)
        try PDF.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.llx == 100)
    }

    @Test
    func `Works in VStack`() throws {
        var context = PDF.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter,
            fontSize: 12,
            lineHeight: 1.0
        )

        let stack = PDF.Stack {
            PDF.Text("Before")
            PDF.Spacer(50)
            PDF.Text("After")
        }

        try PDF.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 146)
    }
}
