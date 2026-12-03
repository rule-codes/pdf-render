import Byte
import Layout
import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.Text Tests` {

    @Test
    func `Creates text with content`() {
        let text = ISO.`32000`.Text("Hello, World!")
        #expect(text.string == "Hello, World!")
    }

    @Test
    func `Creates text with state parameters`() {
        let text = ISO.`32000`.Text(
            "Custom text",
            state: .init(fontSize: 18)
        )

        #expect(text.string == "Custom text")
        #expect(text.state.fontSize == 18)
    }

    @Test
    func `Optional parameters default to nil or initial values`() {
        let text = ISO.`32000`.Text("Simple")

        #expect(text.state.font == nil)
        #expect(text.state.fontSize == nil)
        #expect(text.state.characterSpacing == 0)
        #expect(text.state.wordSpacing == 0)
    }

    @Test
    func `Creates text with full state`() {
        var state = ISO.`32000`.Text.State()
        state.fontSize = 14
        state.characterSpacing = 1
        let text = ISO.`32000`.Text("Styled text", state: state)

        #expect(text.string == "Styled text")
        #expect(text.state.fontSize == 14)
        #expect(text.state.characterSpacing == 1)
    }

    @Test
    func `Renders single line text`() throws {
        var context = ISO.`32000`.Context(
            mediaBox: .letter,
            margins: ISO.`32000`.EdgeInsets(top: 72, leading: 72, bottom: 72, trailing: 72)
        )

        let text = ISO.`32000`.Text("Hello, World!")
        try ISO.`32000`.Text._render(text, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Advances Y after rendering`() throws {
        var context = ISO.`32000`.Context(
            mediaBox: .letter,
            margins: ISO.`32000`.EdgeInsets(top: 72, leading: 72, bottom: 72, trailing: 72)
        )
        let startY = context.layout.box.lly

        let text = ISO.`32000`.Text("Hello")
        try ISO.`32000`.Text._render(text, context: &context)

        #expect(context.layout.box.lly > startY)
    }

    @Test
    func `Uses context font when not specified in state`() throws {
        var context = ISO.`32000`.Context(
            mediaBox: .letter,
            margins: ISO.`32000`.EdgeInsets(top: 72, leading: 72, bottom: 72, trailing: 72)
        )
        context.style.font = ISO.`32000`.Font.courier.bold

        let text = ISO.`32000`.Text("Hello")
        try ISO.`32000`.Text._render(text, context: &context)

        #expect(context.currentPageBuilder.fontsUsed.contains(ISO.`32000`.Font.courier.bold))
    }

    @Test
    func `Wraps long text to multiple lines`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 100,
            availableHeight: 700,
            mediaBox: .letter
        )

        let text = ISO.`32000`.Text("This is a longer text that should wrap to multiple lines")
        let startY = context.layout.box.lly
        try ISO.`32000`.Text._render(text, context: &context)

        let lineHeight = context.style.line.height
        #expect(height(context.layout.box.lly - startY) > lineHeight)
    }

    @Test
    func `Word that exceeds width gets its own line`() throws {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 50,
            availableHeight: 700,
            mediaBox: .letter
        )

        let text = ISO.`32000`.Text("Supercalifragilisticexpialidocious")
        try ISO.`32000`.Text._render(text, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Empty text produces single empty line`() throws {
        var context = ISO.`32000`.Context(
            mediaBox: .letter,
            margins: ISO.`32000`.EdgeInsets(top: 72, leading: 72, bottom: 72, trailing: 72)
        )

        let text = ISO.`32000`.Text("")
        try ISO.`32000`.Text._render(text, context: &context)

        #expect(!context.currentPageBuilder.data.isEmpty)
    }

    @Test
    func `Stores content as bytes`() {
        let text = ISO.`32000`.Text("ABC")
        #expect(text.content == [0x41, 0x42, 0x43].map(Byte.init(bitPattern:)))
    }

    @Test
    func `Creates from raw bytes`() {
        let text = ISO.`32000`.Text(bytes: [0x48, 0x69].map(Byte.init(bitPattern:)))
        #expect(text.string == "Hi")
    }
}
