import PDF_Rendering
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
        let config = ISO.`32000`.Configuration()
        #expect(config.paperSize == .a4)
    }

    @Test
    func `default configuration uses 72 point margins`() {
        let config = ISO.`32000`.Configuration()
        #expect(config.margins == ISO.`32000`.UserSpace.Insets(all: 72))
    }

    @Test
    func `default configuration uses Times font`() {
        let config = ISO.`32000`.Configuration()
        #expect(config.defaultFont == .times)
    }

    @Test
    func `default configuration uses 12 point font size`() {
        let config = ISO.`32000`.Configuration()
        #expect(config.defaultFontSize == 12)
    }

    @Test
    func `default configuration uses black color`() {
        let config = ISO.`32000`.Configuration()
        #expect(config.defaultColor == .black)
    }

    @Test
    func `default configuration uses 1.2 line height`() {
        let config = ISO.`32000`.Configuration()
        #expect(config.lineHeight == 1.2)
    }

    @Test
    func `default configuration uses version 1.7`() {
        let config = ISO.`32000`.Configuration()
        #expect(config.version == .v1_7)
    }

    @Test
    func `default configuration has nil info`() {
        let config = ISO.`32000`.Configuration()
        #expect(config.info == nil)
    }

    @Test
    func `mediaBox equals paperSize`() {
        let config = ISO.`32000`.Configuration(paperSize: .letter)
        #expect(config.mediaBox == .letter)
    }

    @Test
    func `content area subtracts margins from paper size`() {
        let config = ISO.`32000`.Configuration(
            paperSize: .letter,
            margins: .init(all: 72)
        )
        let content = config.content

        #expect(content.width == ISO.`32000`.UserSpace.Width(612 - 144))
        #expect(content.height == ISO.`32000`.UserSpace.Height(792 - 144))
    }

    @Test
    func `custom paper size is stored`() {
        let config = ISO.`32000`.Configuration(paperSize: .legal)
        #expect(config.paperSize == .legal)
    }

    @Test
    func `custom font is stored`() {
        let config = ISO.`32000`.Configuration(defaultFont: .helvetica)
        #expect(config.defaultFont == .helvetica)
    }

    @Test
    func `custom version is stored`() {
        let config = ISO.`32000`.Configuration(version: .v2_0)
        #expect(config.version == .v2_0)
    }

    @Test
    func `info with title and author`() {
        let info = ISO.`32000`.Document.Info(
            title: "Test Document",
            author: "Test Author"
        )
        let config = ISO.`32000`.Configuration(info: info)
        #expect(config.info?.title == "Test Document")
        #expect(config.info?.author == "Test Author")
    }

    @Test
    func `properties are mutable`() {
        var config = ISO.`32000`.Configuration()
        config.paperSize = .letter
        config.defaultFont = .courier
        config.version = .v2_0
        #expect(config.paperSize == .letter)
        #expect(config.defaultFont == .courier)
        #expect(config.version == .v2_0)
    }
}

extension `PDF.Configuration Tests`.Test.`Edge Case` {

    @Test
    func `zero margins produce content equal to paper size`() {
        let config = ISO.`32000`.Configuration(
            paperSize: .a4,
            margins: .zero
        )
        #expect(config.content.width == config.paperSize.width)
        #expect(config.content.height == config.paperSize.height)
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
