import ISO_32000
import ISO_32000_3_Terms_and_definitions
import Layout
import Space
import Testing

@testable import PDF_Render

@Suite
struct `PDF.Spacer Tests` {

    @Test
    func `Creates spacer with height`() {
        let spacer = PDF.Render.Spacer(50)
        #expect(spacer.height == 50)
    }

    @Test
    func `Creates zero-height spacer`() {
        let spacer = PDF.Render.Spacer(0)
        #expect(spacer.height == 0)
    }

    @Test
    func `Does not add content to stream`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let spacer = PDF.Render.Spacer(50)
        try PDF.Render.Spacer._render(spacer, context: &context)

        #expect(context.stream.data.isEmpty)
    }

    @Test
    func `Advances Y by specified height`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let spacer = PDF.Render.Spacer(50)
        try PDF.Render.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.lly == 122)
    }

    @Test
    func `Zero height does not advance Y`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let spacer = PDF.Render.Spacer(0)
        try PDF.Render.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.lly == 72)
    }

    @Test
    func `Does not affect X position`() throws {
        var context = PDF.Render(
            x: 100,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let spacer = PDF.Render.Spacer(50)
        try PDF.Render.Spacer._render(spacer, context: &context)

        #expect(context.layout.box.llx == 100)
    }

    @Test
    func `Works in VStack`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter,
            size: 12,
            leading: 1.0
        )

        let stack = Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack {
            ISO.`32000`.Text("Before")
            PDF.Render.Spacer(50)
            ISO.`32000`.Text("After")
        }

        try Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack._render(stack, context: &context)

        #expect(context.layout.box.lly == 146)
    }
}
