import PDF_Rendering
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
        let outline = ISO.`32000`.Configuration.Outline()
        #expect(outline.openToLevel == 1)
    }

    @Test
    func `default outline has nil color`() {
        let outline = ISO.`32000`.Configuration.Outline()
        #expect(outline.color == nil)
    }

    @Test
    func `default outline has empty flags`() {
        let outline = ISO.`32000`.Configuration.Outline()
        #expect(outline.flags == [])
    }

    @Test
    func `custom openToLevel is stored`() {
        let outline = ISO.`32000`.Configuration.Outline(openToLevel: 3)
        #expect(outline.openToLevel == 3)
    }

    @Test
    func `bold flag is stored`() {
        let outline = ISO.`32000`.Configuration.Outline(flags: .bold)
        #expect(outline.flags.contains(.bold))
    }

    @Test
    func `italic flag is stored`() {
        let outline = ISO.`32000`.Configuration.Outline(flags: .italic)
        #expect(outline.flags.contains(.italic))
    }

    @Test
    func `combined bold and italic flags`() {
        let outline = ISO.`32000`.Configuration.Outline(flags: [.bold, .italic])
        #expect(outline.flags.contains(.bold))
        #expect(outline.flags.contains(.italic))
    }

    @Test
    func `properties are mutable`() {
        var outline = ISO.`32000`.Configuration.Outline()
        outline.openToLevel = 5
        outline.flags = .bold
        #expect(outline.openToLevel == 5)
        #expect(outline.flags == .bold)
    }
}

extension `PDF.Configuration.Outline Tests`.Test.`Edge Case` {

    @Test
    func `openToLevel zero collapses all levels`() {
        let outline = ISO.`32000`.Configuration.Outline(openToLevel: 0)
        #expect(outline.openToLevel == 0)
    }
}
