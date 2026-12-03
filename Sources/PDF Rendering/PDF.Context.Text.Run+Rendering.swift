import ASCII
import Byte
import Layout
public import ISO_32000
import RFC_3986

extension ISO.`32000`.Context.Text.Run {

    public static func renderRuns(
        _ runs: [ISO.`32000`.Context.Text.Run],
        context: inout ISO.`32000`.Context
    ) {
        guard !runs.isEmpty else { return }

        let actualText = buildActualText(from: runs)
        if !actualText.isEmpty {
            context.currentPageBuilder.beginActualTextSpan(actualText)
        }
        defer {
            if !actualText.isEmpty {
                context.currentPageBuilder.endActualTextSpan()
            }
        }

        let maxWidth = context.layout.box.width
        let preserveWhitespace = context.mode.preserveWhitespace

        let wrapAllowed = !context.mode.noWrap

        var state = RenderState()
        state.lineBytes.reserveCapacity(512)
        state.words.reserveCapacity(32)
        state.currentWord.reserveCapacity(64)

        var currentLineWidth: ISO.`32000`.UserSpace.Width = .init(0)
        var lastWasWhitespace = !preserveWhitespace
        var isFirstLine = true
        var currentRunIndex = 0

        var cachedSpaceWidth: ISO.`32000`.UserSpace.Width = .init(0)
        var cachedSpaceFont: ISO.`32000`.Font?
        var cachedSpaceFontSize: ISO.`32000`.UserSpace.Size<1>?

        for run in runs {

            if cachedSpaceFont != run.font || cachedSpaceFontSize != run.fontSize {
                cachedSpaceWidth = run.font.winAnsi.width(
                    of: [Byte(UInt8.ascii.space)],
                    atSize: run.fontSize
                )
                cachedSpaceFont = run.font
                cachedSpaceFontSize = run.fontSize
            }

            for byte in run.bytes {

                switch byte.underlying {
                case .ascii.newline:

                    if !state.currentWord.isEmpty {
                        let width = run.font.winAnsi.width(
                            of: state.currentWord,
                            atSize: run.fontSize
                        )
                        state.appendWord(width: width, runIndex: currentRunIndex)
                        currentLineWidth += width
                    }

                    if !state.words.isEmpty || preserveWhitespace {
                        emitLine(&state, runs: runs, context: &context, isFirstLine: isFirstLine)
                        isFirstLine = false
                    }
                    state.clearLine()
                    currentLineWidth = .init(0)
                    lastWasWhitespace = !preserveWhitespace

                case .ascii.space:

                    if !state.currentWord.isEmpty {
                        let width = run.font.winAnsi.width(
                            of: state.currentWord,
                            atSize: run.fontSize
                        )

                        if state.words.isEmpty {
                            state.appendWord(width: width, runIndex: currentRunIndex)
                            currentLineWidth = width
                        } else if !wrapAllowed || currentLineWidth + width <= maxWidth {
                            state.appendWord(width: width, runIndex: currentRunIndex)
                            currentLineWidth += width
                        } else {

                            emitLine(
                                &state,
                                runs: runs,
                                context: &context,
                                isFirstLine: isFirstLine
                            )
                            isFirstLine = false
                            state.clearLine()
                            state.appendWord(width: width, runIndex: currentRunIndex)
                            currentLineWidth = width
                        }
                        lastWasWhitespace = false
                    }

                    if preserveWhitespace || (!lastWasWhitespace && !state.words.isEmpty) {
                        state.addGap(cachedSpaceWidth)
                        currentLineWidth += cachedSpaceWidth
                    }
                    lastWasWhitespace = true

                case .ascii.htab:

                    if !state.currentWord.isEmpty {
                        let width = run.font.winAnsi.width(
                            of: state.currentWord,
                            atSize: run.fontSize
                        )
                        if state.words.isEmpty || !wrapAllowed
                            || currentLineWidth + width <= maxWidth
                        {
                            state.appendWord(width: width, runIndex: currentRunIndex)
                            currentLineWidth += width
                        } else {
                            emitLine(
                                &state,
                                runs: runs,
                                context: &context,
                                isFirstLine: isFirstLine
                            )
                            isFirstLine = false
                            state.clearLine()
                            state.appendWord(width: width, runIndex: currentRunIndex)
                            currentLineWidth = width
                        }
                    }

                    let tabWidth = cachedSpaceWidth * 4
                    if !wrapAllowed || currentLineWidth + tabWidth <= maxWidth {
                        state.addGap(tabWidth)
                        currentLineWidth += tabWidth
                    }
                    lastWasWhitespace = true

                default:
                    state.currentWord.append(byte)
                }
            }

            if !state.currentWord.isEmpty {
                let width = run.font.winAnsi.width(of: state.currentWord, atSize: run.fontSize)
                if state.words.isEmpty {
                    state.appendWord(width: width, runIndex: currentRunIndex)
                    currentLineWidth = width
                } else if !wrapAllowed || currentLineWidth + width <= maxWidth {
                    state.appendWord(width: width, runIndex: currentRunIndex)
                    currentLineWidth += width
                } else {
                    emitLine(&state, runs: runs, context: &context, isFirstLine: isFirstLine)
                    isFirstLine = false
                    state.clearLine()
                    state.appendWord(width: width, runIndex: currentRunIndex)
                    currentLineWidth = width
                }
                lastWasWhitespace = false
            }

            currentRunIndex += 1
        }

        if !state.words.isEmpty {
            emitLine(&state, runs: runs, context: &context, isFirstLine: isFirstLine)
        }
    }

    private struct RenderState {

        var lineBytes: [Byte] = []

        var words: [WordDescriptor] = []

        var currentWord: [Byte] = []

        mutating func appendWord(width: ISO.`32000`.UserSpace.Width, runIndex: Int) {
            let start = lineBytes.count
            lineBytes.append(contentsOf: currentWord)
            words.append(
                WordDescriptor(
                    byteStart: start,
                    byteLength: currentWord.count,
                    width: width,
                    gapAfter: .init(0),
                    runIndex: runIndex
                )
            )
            currentWord.removeAll(keepingCapacity: true)
        }

        mutating func addGap(_ width: ISO.`32000`.UserSpace.Width) {
            if !words.isEmpty {
                words[words.count - 1].gapAfter += width
            }
        }

        mutating func clearLine() {
            lineBytes.removeAll(keepingCapacity: true)
            words.removeAll(keepingCapacity: true)
        }
    }

    private struct WordDescriptor {
        let byteStart: Int
        let byteLength: Int
        let width: ISO.`32000`.UserSpace.Width
        var gapAfter: ISO.`32000`.UserSpace.Width
        let runIndex: Int
    }

    private static func emitLine(
        _ state: inout RenderState,
        runs: [ISO.`32000`.Context.Text.Run],
        context: inout ISO.`32000`.Context,
        isFirstLine: Bool
    ) {
        guard !state.words.isEmpty else { return }

        let lineHeight = context.style.line.height
        context.page.ensure(height: lineHeight)

        if isFirstLine, let pending = context.list.marker {
            emitListMarker(pending.marker, at: pending.x, context: &context)
            context.list.marker = nil
        }

        let baselineY = context.layout.box.lly + context.style.line.ascent

        var totalWidth: ISO.`32000`.UserSpace.Width = .init(0)
        (0..<state.words.count).forEach { i in
            totalWidth += state.words[i].width
            if i < state.words.count - 1 {
                totalWidth += state.words[i].gapAfter
            }
        }

        let availableWidth = context.layout.box.width
        let alignmentOffset: ISO.`32000`.UserSpace.Width
        switch context.style.textAlign {
        case .leading:
            alignmentOffset = .init(0)

        case .center:
            alignmentOffset = .max(.zero, (availableWidth - totalWidth) / 2)

        case .trailing:
            alignmentOffset = .max(.zero, availableWidth - totalWidth)
        }

        var currentX = context.layout.box.llx + alignmentOffset

        var segmentBytes: [Byte] = []
        segmentBytes.reserveCapacity(256)
        var segmentStartX = currentX
        var segmentWidth: ISO.`32000`.UserSpace.Width = .init(0)
        var currentStyle: StyleKey?

        for word in state.words {
            let run = runs[word.runIndex]

            let wordStyle = StyleKey(run: run, index: word.runIndex)

            if let current = currentStyle, current != wordStyle {

                if !segmentBytes.isEmpty {
                    emitSegment(
                        bytes: segmentBytes,
                        at: segmentStartX,
                        width: segmentWidth,
                        baselineY: baselineY,
                        run: runs[current.runIndex],
                        context: &context
                    )
                    segmentBytes.removeAll(keepingCapacity: true)
                }
                segmentStartX = currentX
                segmentWidth = .init(0)
            }

            let wordBytes = state.lineBytes[word.byteStart..<(word.byteStart + word.byteLength)]
            segmentBytes.append(contentsOf: wordBytes)
            segmentWidth += word.width
            currentStyle = wordStyle

            currentX += word.width

            if word.gapAfter > .init(0) {

                if !segmentBytes.isEmpty, let style = currentStyle {
                    emitSegment(
                        bytes: segmentBytes,
                        at: segmentStartX,
                        width: segmentWidth,
                        baselineY: baselineY,
                        run: runs[style.runIndex],
                        context: &context
                    )
                    segmentBytes.removeAll(keepingCapacity: true)
                }
                currentX += word.gapAfter
                segmentStartX = currentX
                segmentWidth = .init(0)
            }
        }

        if !segmentBytes.isEmpty, let style = currentStyle {
            emitSegment(
                bytes: segmentBytes,
                at: segmentStartX,
                width: segmentWidth,
                baselineY: baselineY,
                run: runs[style.runIndex],
                context: &context
            )
        }

        context.layout.box.lly += lineHeight
    }

    private struct StyleKey: Equatable {
        let runIndex: Int
        let font: ISO.`32000`.Font
        let fontSize: ISO.`32000`.UserSpace.Size<1>
        let color: ISO.`32000`.Color
        let textDecoration: ISO.`32000`.Annotation.TextMarkup.Kind?
        let verticalOffset: ISO.`32000`.UserSpace.Height
        let linkURL: String?
        let internalLinkId: String?

        init(run: ISO.`32000`.Context.Text.Run, index: Int) {
            self.runIndex = index
            self.font = run.font
            self.fontSize = run.fontSize
            self.color = run.color
            self.textDecoration = run.textDecoration
            self.verticalOffset = run.verticalOffset
            self.linkURL = run.linkURL
            self.internalLinkId = run.internalLinkId
        }
    }

    private static func emitSegment(
        bytes: [Byte],
        at x: ISO.`32000`.UserSpace.X,
        width: ISO.`32000`.UserSpace.Width,
        baselineY: ISO.`32000`.UserSpace.Y,
        run: ISO.`32000`.Context.Text.Run,
        context: inout ISO.`32000`.Context
    ) {
        let textY = baselineY - run.verticalOffset

        if case .highlight(let annotationColor) = run.textDecoration {
            let fillColor: ISO.`32000`.Color =
                switch annotationColor {
                case .transparent: .gray(1)
                case .gray(let g): .gray(g)
                case .rgb(let r, let g, let b): .rgb(r: r, g: g, b: b)
                case .cmyk(let c, let m, let y, let k): .cmyk(c: c, m: m, y: y, k: k)
                }
            let bgRect = ISO.`32000`.UserSpace.Rectangle(
                x: x,
                y: textY - (run.fontSize * 0.85).height,
                width: width,
                height: (run.fontSize * 1.15).height
            )
            context.emit.rectangle(bgRect, fill: fillColor, stroke: nil)
        }

        context.emit.text(
            bytes,
            at: ISO.`32000`.UserSpace.Coordinate(x: x, y: textY),
            font: run.font,
            size: run.fontSize,
            color: run.color
        )

        if let decoration = run.textDecoration {
            switch decoration {
            case .underline:
                let underlineY = textY + (run.fontSize * 0.15).height
                let lineWidth = max((run.fontSize * 0.05).width, ISO.`32000`.UserSpace.Width(0.5))
                context.emit.line(
                    from: ISO.`32000`.UserSpace.Coordinate(x: x, y: underlineY),
                    to: ISO.`32000`.UserSpace.Coordinate(x: x + width, y: underlineY),
                    color: run.color,
                    width: lineWidth
                )

            case .strikeOut:
                let xHeight = run.font.metrics.xHeight(atSize: run.fontSize)
                let strikeY = textY - xHeight / 2
                let lineWidth = max((run.fontSize * 0.05).width, ISO.`32000`.UserSpace.Width(0.5))
                context.emit.line(
                    from: ISO.`32000`.UserSpace.Coordinate(x: x, y: strikeY),
                    to: ISO.`32000`.UserSpace.Coordinate(x: x + width, y: strikeY),
                    color: run.color,
                    width: lineWidth
                )

            case .highlight, .squiggly:
                break
            }
        }

        let linkRect = ISO.`32000`.UserSpace.Rectangle(
            x: x,
            y: textY - run.fontSize.height * 0.85,
            width: width,
            height: run.fontSize.height * 1.15
        )
        if let internalId = run.internalLinkId {
            context.addPendingInternalLink(rect: linkRect, targetId: internalId)
        } else if let url = run.linkURL {
            context.addLinkAnnotation(rect: linkRect, uri: IETF.RFC.`3986`.URI(unchecked: url))
        }
    }

    private static func emitListMarker(
        _ marker: ISO.`32000`.Context.List.Marker,
        at markerX: ISO.`32000`.UserSpace.X,
        context: inout ISO.`32000`.Context
    ) {
        let markerBaselineY = context.layout.box.lly + context.style.line.ascent
        let baseFont = context.style.font
        let baseFontSize = context.style.fontSize

        switch marker {
        case .text(let bytes, let font):
            context.emit.text(
                bytes,
                at: ISO.`32000`.UserSpace.Coordinate(x: markerX, y: markerBaselineY),
                font: font,
                size: context.style.fontSize,
                color: context.style.color
            )

        case .strokedCircle(let circle, let strokeWidth):
            let xHeight = baseFont.metrics.xHeight(atSize: baseFontSize)
            let centerY = markerBaselineY - xHeight * 0.6
            let centerX = markerX + circle.radius
            context.emit.circle(
                center: ISO.`32000`.UserSpace.Coordinate(x: centerX, y: centerY),
                radius: circle.radius,
                fill: nil,
                stroke: context.style.color,
                strokeWidth: strokeWidth
            )

        case .filledCircle(let circle):
            let xHeight = baseFont.metrics.xHeight(atSize: baseFontSize)
            let centerY = markerBaselineY - xHeight / 2
            let centerX = markerX + circle.radius
            context.emit.circle(
                center: ISO.`32000`.UserSpace.Coordinate(x: centerX, y: centerY),
                radius: circle.radius,
                fill: context.style.color,
                stroke: nil
            )

        case .filledSquare(let square):
            let xHeight = baseFont.metrics.xHeight(atSize: baseFontSize)
            let halfXHeight = xHeight / 2
            let halfSquareHeight = square.height / 2
            let squareY = markerBaselineY - halfXHeight - halfSquareHeight
            let rect = ISO.`32000`.UserSpace.Rectangle(
                x: markerX,
                y: squareY,
                width: square.width,
                height: square.height
            )
            context.emit.rectangle(rect, fill: context.style.color, stroke: nil)
        }
    }

    private static func buildActualText(from runs: [ISO.`32000`.Context.Text.Run]) -> String {

        let totalBytes = runs.reduce(0) { $0 + $1.bytes.count }
        var utf8Buffer: [Byte] = []
        utf8Buffer.reserveCapacity(totalBytes)

        var lastWasSpace = true

        for run in runs {
            guard !run.bytes.isEmpty else { continue }

            for byte in run.bytes {
                if ASCII.Code(unchecked: byte).isWhitespace {

                    if !lastWasSpace {
                        utf8Buffer.append(.ascii.space)
                        lastWasSpace = true
                    }
                } else if byte.underlying < 0x80 {

                    utf8Buffer.append(byte)
                    lastWasSpace = false
                } else if let scalar = ISO.`32000`.WinAnsiEncoding.decode(byte) {

                    for unit in scalar.utf8 {
                        utf8Buffer.append(Byte(bitPattern: unit))
                    }
                    lastWasSpace = false
                } else {

                    utf8Buffer.append(.ascii.questionMark)
                    lastWasSpace = false
                }
            }
        }

        return String(decoding: utf8Buffer, as: UTF8.self)
    }
}
