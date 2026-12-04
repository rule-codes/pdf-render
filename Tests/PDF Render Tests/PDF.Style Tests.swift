import ISO_32000
import PDF_Render
import Testing

enum `PDF.Style Tests` {}

extension `PDF.Style Tests` {
    @Suite
    struct Test {
        @Suite struct `Edge Case` {}
    }
}

extension `PDF.Style Tests`.Test.`Edge Case` {

    @Test
    func `font survives repeated copies through its variants`() {
        var font = ISO.`32000`.Font.helvetica
        for _ in 0..<100 {
            font = font.bold
            font = font.italic
            font = font.regular
        }
        #expect(font.weight == .regular)
    }

    @Test
    func `font assigned through the render's style in place`() {
        var render = PDF.Render(paper: .letter, margins: .init(all: 72))
        render.style.font = render.style.font.bold
        #expect(render.style.font.weight == .bold)
    }
}
