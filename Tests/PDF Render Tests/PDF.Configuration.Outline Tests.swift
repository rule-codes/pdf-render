import PDF_Render
import Testing

enum `PDF.Configuration.Outline Tests` {}

extension `PDF.Configuration.Outline Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `PDF.Configuration.Outline Tests`.Test.Unit {

    @Test
    func `default outline opens to level 1`() {
        let outline = PDF.Render.Outline()
        #expect(outline.open == 1)
    }

    @Test
    func `default outline has nil color`() {
        let outline = PDF.Render.Outline()
        #expect(outline.color == nil)
    }

    @Test
    func `default outline has empty flags`() {
        let outline = PDF.Render.Outline()
        #expect(outline.flags == [])
    }

    @Test
    func `custom open is stored`() {
        let outline = PDF.Render.Outline(open: 3)
        #expect(outline.open == 3)
    }

    @Test
    func `bold flag is stored`() {
        let outline = PDF.Render.Outline(flags: .bold)
        #expect(outline.flags.contains(.bold))
    }

    @Test
    func `italic flag is stored`() {
        let outline = PDF.Render.Outline(flags: .italic)
        #expect(outline.flags.contains(.italic))
    }

    @Test
    func `combined bold and italic flags`() {
        let outline = PDF.Render.Outline(flags: [.bold, .italic])
        #expect(outline.flags.contains(.bold))
        #expect(outline.flags.contains(.italic))
    }

    @Test
    func `properties are mutable`() {
        var outline = PDF.Render.Outline()
        outline.open = 5
        outline.flags = .bold
        #expect(outline.open == 5)
        #expect(outline.flags == .bold)
    }
}

extension `PDF.Configuration.Outline Tests`.Test.`Edge Case` {

    @Test
    func `open zero collapses all levels`() {
        let outline = PDF.Render.Outline(open: 0)
        #expect(outline.open == 0)
    }
}
