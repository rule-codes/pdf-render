import ISO_32000
import Layout
import Space_Test_Support
import Testing

@testable import PDF_Render

@Suite
struct `PDF.Context Tests` {

    @Test
    func `Creates context with all parameters`() {
        let context = PDF.Render(
            x: 100,
            y: 200,
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter,
            font: .times,
            size: 14,
            color: .blue,
            leading: 1.5
        )

        #expect(context.layout.box.llx == 100)
        #expect(context.layout.box.lly == 200)
        #expect(context.layout.box.width == 400)
        #expect(context.layout.box.height == 600)
        #expect(context.style.font == .times)
        #expect(context.style.size == 14)
        #expect(context.style.color == .blue)
        #expect(context.style.leading == 1.5)
    }

    @Test
    func `Uses default values`() {
        let context = PDF.Render(
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter
        )

        #expect(context.layout.box.llx == 0)
        #expect(context.layout.box.lly == 0)
        #expect(context.style.font == .helvetica)
        #expect(context.style.size == 12)
        #expect(context.style.color == .black)
        #expect(context.style.leading == 1.2)
    }

    @Test
    func `Creates context from mediaBox and margins`() {
        let context = PDF.Render(
            paper: .letter,
            margins: ISO.`32000`.EdgeInsets(all: 72)
        )

        #expect(context.layout.box.llx == 72)
        #expect(context.layout.box.lly == 72)
        #expect(context.layout.box.width == 468)
        #expect(context.layout.box.height == 648)
    }

    @Test
    func `Creates context from A4 mediaBox`() {
        let context = PDF.Render(
            paper: .a4,
            margins: ISO.`32000`.EdgeInsets(all: 72)
        )

        #expect(context.layout.box.llx == 72)
        #expect(context.layout.box.lly == 72)
    }

    @Test
    func `Calculates line height points`() {
        let context = PDF.Render(
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter,
            size: 12,
            leading: 1.2
        )

        let leading = context.style.line.height
        #expect(leading > 14.39 && leading < 14.41)
    }

    @Test
    func `Different font sizes affect line height`() {
        let small = PDF.Render(
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter,
            size: 10,
            leading: 1.2
        )

        let large = PDF.Render(
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter,
            size: 20,
            leading: 1.2
        )

        #expect(large.style.line.height == small.style.line.height * 2.0)
    }

    @Test
    func `Advance line moves Y by line height`() {
        var context = PDF.Render(
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter,
            size: 12,
            leading: 1.2
        )

        let startY = context.layout.box.lly
        context.advance.line()

        let advancedHeight: ISO.`32000`.UserSpace.Dy = context.layout.box.lly - startY
        #expect(advancedHeight > 14.39 && advancedHeight < 14.41)
    }

    @Test
    func `Advance Y by specific amount`() {
        var context = PDF.Render(
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter
        )

        context.advance(ISO.`32000`.UserSpace.Height(50))

        #expect(context.layout.box.lly == 50)
    }

    @Test
    func `Multiple advance calls accumulate`() {
        var context = PDF.Render(
            y: 100,
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter
        )

        context.advance(ISO.`32000`.UserSpace.Height(10))
        context.advance(ISO.`32000`.UserSpace.Height(20))
        context.advance(ISO.`32000`.UserSpace.Height(30))

        #expect(context.layout.box.lly == 160)
    }

    @Test
    func `Context is mutable`() {
        var context = PDF.Render(
            availableWidth: 400,
            availableHeight: 600,
            paper: .letter
        )

        context.layout.box.llx = 100
        context.layout.box.lly = 200
        context.style.font = .courier.bold
        context.style.size = 16
        context.style.color = .red

        #expect(context.layout.box.llx == 100)
        #expect(context.layout.box.lly == 200)
        #expect(context.style.font == .courier.bold)
        #expect(context.style.size == 16)
        #expect(context.style.color == .red)
    }
}
