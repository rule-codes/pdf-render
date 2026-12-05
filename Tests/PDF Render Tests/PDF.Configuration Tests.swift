import PDF_Render
import Testing

enum `PDF.Configuration Tests` {}

extension `PDF.Configuration Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `PDF.Configuration Tests`.Test.Unit {

    @Test
    func `default configuration uses A4 paper size`() {
        let config = PDF.Render.Configuration()
        #expect(config.paper == .a4)
    }

    @Test
    func `default configuration uses 72 point margins`() {
        let config = PDF.Render.Configuration()
        #expect(config.margins == ISO.`32000`.UserSpace.Insets(all: 72))
    }

    @Test
    func `default configuration uses Times font`() {
        let config = PDF.Render.Configuration()
        #expect(config.text.font == .times)
    }

    @Test
    func `default configuration uses 12 point font size`() {
        let config = PDF.Render.Configuration()
        #expect(config.text.size == 12)
    }

    @Test
    func `default configuration uses black color`() {
        let config = PDF.Render.Configuration()
        #expect(config.text.color == .black)
    }

    @Test
    func `default configuration uses 1.2 leading`() {
        let config = PDF.Render.Configuration()
        #expect(config.text.leading == 1.2)
    }

    @Test
    func `default configuration uses version 1.7`() {
        let config = PDF.Render.Configuration()
        #expect(config.version == .v1_7)
    }

    @Test
    func `default configuration has nil info`() {
        let config = PDF.Render.Configuration()
        #expect(config.info == nil)
    }

    @Test
    func `content area subtracts margins from paper size`() {
        let config = PDF.Render.Configuration(
            paper: .letter,
            margins: .init(all: 72)
        )
        let content = config.content

        #expect(content.width == ISO.`32000`.UserSpace.Width.quantized(612 - 144))
        #expect(content.height == ISO.`32000`.UserSpace.Height.quantized(792 - 144))
    }

    @Test
    func `custom paper size is stored`() {
        let config = PDF.Render.Configuration(paper: .legal)
        #expect(config.paper == .legal)
    }

    @Test
    func `custom font is stored`() {
        let config = PDF.Render.Configuration(text: .init(font: .helvetica, size: 12, color: .black, leading: 1.2))
        #expect(config.text.font == .helvetica)
    }

    @Test
    func `custom version is stored`() {
        let config = PDF.Render.Configuration(version: .v2_0)
        #expect(config.version == .v2_0)
    }

    @Test
    func `info with title and author`() {
        let info = ISO.`32000`.Document.Info(
            title: "Test Document",
            author: "Test Author"
        )
        let config = PDF.Render.Configuration(info: info)
        #expect(config.info?.title == "Test Document")
        #expect(config.info?.author == "Test Author")
    }

    @Test
    func `properties are mutable`() {
        var config = PDF.Render.Configuration()
        config.paper = .letter
        config.text.font = .courier
        config.version = .v2_0
        #expect(config.paper == .letter)
        #expect(config.text.font == .courier)
        #expect(config.version == .v2_0)
    }
}

extension `PDF.Configuration Tests`.Test.`Edge Case` {

    @Test
    func `zero margins produce content equal to paper size`() {
        let config = PDF.Render.Configuration(
            paper: .a4,
            margins: .zero
        )
        #expect(config.content.width == config.paper.width)
        #expect(config.content.height == config.paper.height)
    }

    @Test
    func `all paper sizes are available`() {
        let sizes: [ISO.`32000`.UserSpace.Rectangle] = [.a3, .a4, .a5, .letter, .legal, .tabloid]
        #expect(sizes.count == 6)
    }

    @Test
    func `all PDF versions are available`() {
        let versions = ISO.`32000`.Version.allCases
        #expect(versions.count == 5)
        #expect(versions.contains(.v1_4))
        #expect(versions.contains(.v1_5))
        #expect(versions.contains(.v1_6))
        #expect(versions.contains(.v1_7))
        #expect(versions.contains(.v2_0))
    }
}
