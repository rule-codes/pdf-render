import Layout
import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.Context Tests` {

    @Test
    func `Creates context with all parameters`() {
        let context = ISO.`32000`.Context(
            x: 100,
            y: 200,
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter,
            font: .times,
            fontSize: 14,
            color: .blue,
            lineHeight: 1.5
        )

        #expect(context.layout.box.llx == 100)
        #expect(context.layout.box.lly == 200)
        #expect(context.layout.box.width == 400)
        #expect(context.layout.box.height == 600)
        #expect(context.style.font == .times)
        #expect(context.style.fontSize == 14)
        #expect(context.style.color == .blue)
        #expect(context.style.lineHeight == 1.5)
    }

    @Test
    func `Uses default values`() {
        let context = ISO.`32000`.Context(
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter
        )

        #expect(context.layout.box.llx == 0)
        #expect(context.layout.box.lly == 0)
        #expect(context.style.font == .helvetica)
        #expect(context.style.fontSize == 12)
        #expect(context.style.color == .black)
        #expect(context.style.lineHeight == 1.2)
    }

    @Test
    func `Creates context from mediaBox and margins`() {
        let context = ISO.`32000`.Context(
            mediaBox: .letter,
            margins: ISO.`32000`.EdgeInsets(all: 72)
        )

        #expect(context.layout.box.llx == 72)
        #expect(context.layout.box.lly == 72)
        #expect(context.layout.box.width == 468)
        #expect(context.layout.box.height == 648)
    }

    @Test
    func `Creates context from A4 mediaBox`() {
        let context = ISO.`32000`.Context(
            mediaBox: .a4,
            margins: ISO.`32000`.EdgeInsets(all: 72)
        )

        #expect(context.layout.box.llx == 72)
        #expect(context.layout.box.lly == 72)
    }

    @Test
    func `Calculates line height points`() {
        let context = ISO.`32000`.Context(
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter,
            fontSize: 12,
            lineHeight: 1.2
        )

        let lineHeight = context.style.line.height
        #expect(lineHeight > 14.39 && lineHeight < 14.41)
    }

    @Test
    func `Different font sizes affect line height`() {
        let small = ISO.`32000`.Context(
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter,
            fontSize: 10,
            lineHeight: 1.2
        )

        let large = ISO.`32000`.Context(
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter,
            fontSize: 20,
            lineHeight: 1.2
        )

        #expect(large.style.line.height == small.style.line.height * 2.0)
    }

    @Test
    func `Advance line moves Y by line height`() {
        var context = ISO.`32000`.Context(
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter,
            fontSize: 12,
            lineHeight: 1.2
        )

        let startY = context.layout.box.lly
        context.advance.line()

        let advancedHeight: ISO.`32000`.UserSpace.Dy = context.layout.box.lly - startY
        #expect(advancedHeight > 14.39 && advancedHeight < 14.41)
    }

    @Test
    func `Advance Y by specific amount`() {
        var context = ISO.`32000`.Context(
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter
        )

        context.advance(ISO.`32000`.UserSpace.Height(50))

        #expect(context.layout.box.lly == 50)
    }

    @Test
    func `Multiple advance calls accumulate`() {
        var context = ISO.`32000`.Context(
            y: 100,
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter
        )

        context.advance(ISO.`32000`.UserSpace.Height(10))
        context.advance(ISO.`32000`.UserSpace.Height(20))
        context.advance(ISO.`32000`.UserSpace.Height(30))

        #expect(context.layout.box.lly == 160)
    }

    @Test
    func `Context is mutable`() {
        var context = ISO.`32000`.Context(
            availableWidth: 400,
            availableHeight: 600,
            mediaBox: .letter
        )

        context.layout.box.llx = 100
        context.layout.box.lly = 200
        context.style.font = .courier.bold
        context.style.fontSize = 16
        context.style.color = .red

        #expect(context.layout.box.llx == 100)
        #expect(context.layout.box.lly == 200)
        #expect(context.style.font == .courier.bold)
        #expect(context.style.fontSize == 16)
        #expect(context.style.color == .red)
    }
}
