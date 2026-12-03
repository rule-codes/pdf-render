import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.Divider Tests` {

    @Test
    func `Creates divider with defaults`() {
        let divider = ISO.`32000`.Divider()

        #expect(divider.color == .gray50)
        #expect(divider.thickness == 0.5)
        #expect(divider.padding == 6)
    }

    @Test
    func `Creates divider with custom values`() {
        let divider = ISO.`32000`.Divider(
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
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let divider = ISO.`32000`.Divider()
        try ISO.`32000`.Divider._render(divider, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Advances Y by padding plus thickness`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )

        let divider = ISO.`32000`.Divider(thickness: 2.0, padding: 10)
        try ISO.`32000`.Divider._render(divider, context: &context)

        #expect(context.layout.box.lly == 94)
    }
}
