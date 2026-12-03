import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.Spacer Tests` {

    @Test
    func `Creates spacer with height`() {
        let spacer = ISO.`32000`.Spacer(50)
        #expect(spacer.height == 50)
    }

    @Test
    func `Creates zero-height spacer`() {
        let spacer = ISO.`32000`.Spacer(0)
        #expect(spacer.height == 0)
    }

    @Test
    func `Does not add content to stream`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let spacer = ISO.`32000`.Spacer(50)
        try ISO.`32000`.Spacer._render(spacer, context: &context)

        #expect(context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Advances Y by specified height`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let spacer = ISO.`32000`.Spacer(50)
        try ISO.`32000`.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.lly == 122)
    }

    @Test
    func `Zero height does not advance Y`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let spacer = ISO.`32000`.Spacer(0)
        try ISO.`32000`.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.lly == 72)
    }

    @Test
    func `Does not affect X position`() throws {
        var context = ISO.`32000`.Context(
            x: 100,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let spacer = ISO.`32000`.Spacer(50)
        try ISO.`32000`.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.llx == 100)
    }

    @Test
    func `Works in VStack`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter,
            fontSize: 12,
            lineHeight: 1.0
        )

        let stack = ISO.`32000`.Stack {
            ISO.`32000`.Text("Before")
            ISO.`32000`.Spacer(50)
            ISO.`32000`.Text("After")
        }

        try ISO.`32000`.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 146)
    }
}
