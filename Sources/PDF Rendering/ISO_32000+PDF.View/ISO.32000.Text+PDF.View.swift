import Byte
import Layout
import ISO_32000

extension ISO.`32000`.Text: ISO.`32000`.View {

    public var body: Never { Self.unrendered }

    public static func _render(_ text: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {

        guard text.unencodable.isEmpty else { throw .unencodable(text.unencodable) }

        let font = text.state.font.flatMap { context.fonts[$0.name] } ?? context.style.font
        let fontSize = text.state.fontSize ?? context.style.fontSize

        if context.spacing.isHorizontal {
            try _renderHorizontal(text, font: font, fontSize: fontSize, context: &context)
        } else {
            try _renderVertical(text, font: font, fontSize: fontSize, context: &context)
        }
    }

    private static func _renderVertical(
        _ text: Self,
        font: ISO.`32000`.Font,
        fontSize: ISO.`32000`.UserSpace.Size<1>,
        context: inout ISO.`32000`.Context
    ) throws(ISO.`32000`.Context.Text.Error) {

        let lines = wrapBytes(
            text.content,
            font: font,
            size: fontSize,
            maxWidth: context.layout.box.width
        )

        for line in lines {

            context.page.ensure(height: context.style.line.height)

            let baselineY: ISO.`32000`.UserSpace.Y =
                context.layout.box.lly + font.metrics.ascender(atSize: fontSize)

            context.emit.text(
                line,
                at: ISO.`32000`.UserSpace.Coordinate(x: context.layout.box.llx, y: baselineY),
                font: font,
                size: fontSize,
                color: context.style.color
            )

            context.advance.line()
        }
    }

    private static func _renderHorizontal(
        _ text: Self,
        font: ISO.`32000`.Font,
        fontSize: ISO.`32000`.UserSpace.Size<1>,
        context: inout ISO.`32000`.Context
    ) throws(ISO.`32000`.Context.Text.Error) {

        context.page.ensure(height: context.style.line.height)

        let textWidth = font.winAnsi.width(of: text.content, atSize: fontSize)

        let baselineY = context.layout.box.lly + font.metrics.ascender(atSize: fontSize)

        context.emit.text(
            text.content,
            at: ISO.`32000`.UserSpace.Coordinate(x: context.layout.box.llx, y: baselineY),
            font: font,
            size: fontSize,
            color: context.style.color
        )

        context.advance.x(textWidth)
        context.advance.line()
    }

    private static func wrapBytes(
        _ bytes: [Byte],
        font: ISO.`32000`.Font,
        size: ISO.`32000`.UserSpace.Size<1>,
        maxWidth: ISO.`32000`.UserSpace.Width
    ) -> [[Byte]] {
        guard !bytes.isEmpty else { return [[]] }

        let spaceByte = Byte(UInt8.ascii.space)

        let spaceWidth = font.winAnsi.width(of: [spaceByte], atSize: size)

        var lines: [[Byte]] = []
        var currentLine: [Byte] = []
        var currentLineWidth: ISO.`32000`.UserSpace.Width = .zero
        var currentWord: [Byte] = []

        currentLine.reserveCapacity(256)
        currentWord.reserveCapacity(64)

        func processWord() {
            guard !currentWord.isEmpty else { return }

            let wordWidth = font.winAnsi.width(of: currentWord, atSize: size)

            if currentLine.isEmpty {

                if wordWidth > maxWidth {

                    lines.append(currentWord)
                } else {
                    currentLine = currentWord
                    currentLineWidth = wordWidth
                }
            } else {

                let potentialWidth = currentLineWidth + spaceWidth + wordWidth
                if potentialWidth <= maxWidth {
                    currentLine.append(spaceByte)
                    currentLine.append(contentsOf: currentWord)
                    currentLineWidth = potentialWidth
                } else {

                    currentLine.append(spaceByte)
                    lines.append(currentLine)
                    currentLine = currentWord
                    currentLineWidth = wordWidth
                }
            }
            currentWord = []
        }

        for byte in bytes {
            if byte == spaceByte {
                processWord()
            } else {
                currentWord.append(byte)
            }
        }

        processWord()

        if !currentLine.isEmpty {
            lines.append(currentLine)
        }

        return lines.isEmpty ? [[]] : lines
    }
}
