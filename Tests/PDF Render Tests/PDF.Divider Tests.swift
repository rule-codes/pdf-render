import ISO_32000
import Space_Test_Support
import Testing

@testable import PDF_Render

@Suite
struct `PDF.Divider Tests` {

    @Test
    func `Creates divider with defaults`() {
        let divider = PDF.Render.Divider()

        #expect(divider.color == .gray50)
        #expect(divider.thickness == 0.5)
        #expect(divider.padding == 6)
    }

    @Test
    func `Creates divider with custom values`() {
        let divider = PDF.Render.Divider(
            color: .red,
            thickness: 2.0,
            padding: 10
        )

        #expect(divider.color == .red)
        #expect(divider.thickness == 2.0)
        #expect(divider.padding == 10)
    }

    @Test
    func `Creates graphics content`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let divider = PDF.Render.Divider()
        try PDF.Render.Divider._render(divider, context: &context)

        #expect(!context.stream.data.isEmpty)
    }

    @Test
    func `Advances Y by padding plus thickness`() throws {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )

        let divider = PDF.Render.Divider(thickness: 2.0, padding: 10)
        try PDF.Render.Divider._render(divider, context: &context)

        #expect(context.layout.box.lly == 94)
    }
}
