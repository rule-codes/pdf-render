import Byte
public import Copy_on_Write
import Geometry
public import IETF_RFC_3986
public import ISO_32000
public import ISO_32000_3_Terms_and_definitions
import Layout
import Ordinal
public import Renderer
public import Renderer_Document

extension PDF {

    /// The state of rendering views to ISO 32000 pages: where the next content goes, its style, and the pages done.
    @CoW
    public struct Render: Sendable {

        public var layout: Frame

        public var style: Style

        public var margin: Margin = .init()

        public var padding: Padding = .init()

        public var constraint: Constraint = .init()

        public var spacing: Spacing = .init()

        public var inline: Inline = .init()

        public var list: List.State = .init()

        public var link: Link = .init()

        public var mode: Mode = .init()

        internal var text: Text.State = .init()

        internal var row: Row = .init()

        public var graphics: ISO.`32000`.Graphics.State.Stack<ISO.`32000`.GraphicsState>

        public var fonts: [String: ISO.`32000`.Font] = [:]

        internal var lastY: ISO.`32000`.UserSpace.Y?

        internal var scopes: [Scope] = []

        public var paper: ISO.`32000`.UserSpace.Rectangle

        public var finished: [ISO.`32000`.Page] = []

        public var stream: ISO.`32000`.Content.Stream.Builder = .init()

        public var annotations: [ISO.`32000`.Annotation] = []
    }
}

extension PDF.Render {

    public var top: ISO.`32000`.UserSpace.Y {
        paper.ury
    }
}

extension PDF.Render {

    public init(
        layoutBox: ISO.`32000`.UserSpace.Rectangle,
        paper: ISO.`32000`.UserSpace.Rectangle,
        style: Style = .init(
            font: .helvetica,
            size: 12,
            color: .black,
            leading: 1.2
        ),
        graphicsStack: ISO.`32000`.Graphics.State.Stack<ISO.`32000`.GraphicsState> = .init(
            initial: .init()
        )
    ) {
        self.init(
            layout: Frame(box: layoutBox, initial: layoutBox, maxY: layoutBox.ury),
            style: style,
            graphics: graphicsStack,
            paper: paper
        )
    }

    public init(
        x: ISO.`32000`.UserSpace.X = .quantized(0),
        y: ISO.`32000`.UserSpace.Y = .quantized(0),
        availableWidth: ISO.`32000`.UserSpace.Width,
        availableHeight: ISO.`32000`.UserSpace.Height,
        paper: ISO.`32000`.UserSpace.Rectangle,
        font: ISO.`32000`.Font = .helvetica,
        size: ISO.`32000`.UserSpace.Size<1> = 12,
        color: ISO.`32000`.Color = .black,
        leading: Scale<1, Double> = 1.2
    ) {
        let box = ISO.`32000`.UserSpace.Rectangle(
            x: x,
            y: y,
            width: availableWidth,
            height: availableHeight
        )
        self.init(
            layoutBox: box,
            paper: paper,
            style: .init(
                font: font,
                size: size,
                color: color,
                leading: leading
            )
        )
    }

    public init(
        paper: ISO.`32000`.UserSpace.Rectangle,
        margins: ISO.`32000`.UserSpace.Insets
    ) {
        let contentWidth = paper.width - ISO.`32000`.UserSpace.Width(_unchecked: margins.horizontal)
        let contentHeight = paper.height - ISO.`32000`.UserSpace.Height(_unchecked: margins.vertical)
        self.init(
            x: .zero + ISO.`32000`.UserSpace.Width(_unchecked: margins.leading),
            y: .zero + ISO.`32000`.UserSpace.Height(_unchecked: margins.top),
            availableWidth: contentWidth,
            availableHeight: contentHeight,
            paper: paper
        )
    }
}

extension PDF.Render {
    public init(
        _ configuration: PDF.Render.Configuration
    ) {
        let contentWidth = configuration.paper.width - ISO.`32000`.UserSpace.Width(_unchecked: configuration.margins.horizontal)
        let contentHeight = configuration.paper.height - ISO.`32000`.UserSpace.Height(_unchecked: configuration.margins.vertical)

        self = PDF.Render(
            x: .zero + ISO.`32000`.UserSpace.Width(_unchecked: configuration.margins.leading),
            y: .zero + ISO.`32000`.UserSpace.Height(_unchecked: configuration.margins.top),
            availableWidth: contentWidth,
            availableHeight: contentHeight,
            paper: configuration.paper,
            font: configuration.text.font,
            size: configuration.text.size,
            color: configuration.text.color,
            leading: configuration.text.leading
        )
    }
}

extension PDF.Render {

    internal mutating func updateRowMaxY() {
        if let startY = row.startY {
            let currentMaxY = row.maxY ?? startY
            if layout.box.lly > currentMaxY {
                row.maxY = layout.box.lly
            }
        }
    }
}

extension PDF.Render {

    internal mutating func beginRow<Failure: Swift.Error>(
        measuring body: (inout PDF.Render) throws(Failure) -> Void
    ) throws(Failure) -> ISO.`32000`.UserSpace.Y {
        if !mode.measurement {
            let rowHeight = try measure(body)
            if page.ensure(height: rowHeight) {
                row.startY = layout.box.lly
                row.maxY = layout.box.lly
            }
        }

        let rowStartY = row.startY ?? layout.box.lly
        row.startY = rowStartY
        return rowStartY
    }

    internal mutating func renderRowCell<Failure: Swift.Error>(
        startY rowStartY: inout ISO.`32000`.UserSpace.Y,
        _ cell: (inout PDF.Render) throws(Failure) -> Void
    ) throws(Failure) {
        if let spacing = self.spacing.horizontal,
            let lastX = row.lastX,
            layout.box.llx > lastX
        {
            advance.x(spacing)
        }

        let xBefore = layout.box.llx

        let pagesBefore = finished.count
        let virtualBreaksBefore = mode.breaks

        layout.box.lly = rowStartY

        try cell(&self)

        if finished.count > pagesBefore
            || mode.breaks > virtualBreaksBefore
        {
            rowStartY = layout.initial.lly
            row.startY = rowStartY
            row.maxY = layout.box.lly
        }

        updateRowMaxY()

        if layout.box.llx > xBefore {
            row.lastX = xBefore
        }
    }
}

extension PDF.Render {

    public mutating func append(inline run: PDF.Render.Run) {
        self.inline.runs.append(run)
    }
}

extension PDF.Render {

    public mutating func push(list type: List) {
        let startIndex: Int
        switch type {
        case .unordered:
            startIndex = 0

        case .ordered(let start):
            startIndex = start
        }
        list.stack.append((type: type, currentIndex: startIndex))
    }

    public mutating func marker() -> Marker {
        guard !list.stack.isEmpty else {
            return .text(bytes: [ISO.`32000`.WinAnsiEncoding.Code.bullet], font: style.font)
        }
        let index = list.stack.endIndex - 1
        switch list.stack[index].type {
        case .unordered:

            let totalDepth = list.stack.count
            switch totalDepth {
            case 1:

                return .text(bytes: [ISO.`32000`.WinAnsiEncoding.Code.bullet], font: style.font)

            case 2:

                let radius = (style.size * 0.14).length
                let strokeWidth = (style.size * 0.05).width
                do throws(Magnitude<Double>.Error) {
                    return .strokedCircle(try ISO.`32000`.UserSpace.Circle(radius: radius), strokeWidth: strokeWidth)
                } catch {
                    return .text(bytes: [ISO.`32000`.WinAnsiEncoding.Code.bullet], font: style.font)
                }

            default:

                let squareSize = style.size * 0.22

                let rect = ISO.`32000`.UserSpace.Rectangle(
                    x: .quantized(0),
                    y: .quantized(0),
                    width: squareSize.width,
                    height: squareSize.height
                )
                return .filledSquare(rect)
            }

        case .ordered:
            let num = list.stack[index].currentIndex
            list.stack[index].currentIndex += 1

            return .text(bytes: "\(num).".utf8.map(Byte.init(bitPattern:)), font: style.font)
        }
    }
}

extension PDF.Render {

    public mutating func annotate(
        rect: ISO.`32000`.UserSpace.Rectangle,
        uri: IETF.RFC.`3986`.URI
    ) {
        let link = ISO.`32000`.Annotation.Link(uri: uri)
        let annotation = ISO.`32000`.Annotation(rect: rect, content: .link(link))
        annotations.append(annotation)
    }

    public mutating func annotate(
        rect: ISO.`32000`.UserSpace.Rectangle,
        destination: ISO.`32000`.Destination
    ) {
        let link = ISO.`32000`.Annotation.Link(destination: destination)
        let annotation = ISO.`32000`.Annotation(rect: rect, content: .link(link))
        annotations.append(annotation)
    }

    public mutating func annotate(
        rect: ISO.`32000`.UserSpace.Rectangle,
        anchor: String
    ) {
        link.pending.append(
            Reference(
                anchor: anchor,
                page: Ordinal(UInt(finished.count)),
                bounds: rect
            )
        )
    }

    public var remaining: ISO.`32000`.UserSpace.Height {
        .max(.zero, height(layout.maxY - layout.box.lly))
    }

    public var pages: [ISO.`32000`.Page] {
        var allPages = finished
        if !stream.data.isEmpty || text.blockOpen {

            var data = stream.data
            if text.blockOpen {
                if !data.isEmpty {
                    data.append(.ascii.lf)
                }
                data.append(contentsOf: [Byte](utf8: "ET"))
            }
            let currentStream = ISO.`32000`.Content.Stream(
                data: data,
                fontsUsed: stream.fontsUsed,
                imagesUsed: stream.imagesUsed
            )
            let currentPage = ISO.`32000`.Page(
                mediaBox: paper,
                contentStream: currentStream,
                annotations: annotations
            )
            allPages.append(currentPage)
        }
        return allPages
    }

    public static func resolve(
        pages: [ISO.`32000`.Page],
        pending: [Reference],
        destinations: [String: (pageNumber: Int, yPosition: ISO.`32000`.UserSpace.Y)]
    ) -> [ISO.`32000`.Page] {
        guard !pending.isEmpty else { return pages }

        var linksByPage: [Ordinal: [Reference]] = [:]
        for link in pending {
            linksByPage[link.page, default: []].append(link)
        }

        return pages.enumerated().map { index, page in
            guard let pageLinks = linksByPage[Ordinal(UInt(index))], !pageLinks.isEmpty else {
                return page
            }

            var newAnnotations = page.annotations
            for pendingLink in pageLinks {
                if let dest = destinations[pendingLink.anchor] {

                    let destination = ISO.`32000`.Destination.xyz(
                        page: dest.pageNumber - 1,
                        left: nil,
                        top: dest.yPosition,
                        zoom: nil
                    )
                    let link = ISO.`32000`.Annotation.Link(destination: destination)
                    let annotation = ISO.`32000`.Annotation(rect: pendingLink.bounds, content: .link(link))
                    newAnnotations.append(annotation)
                }
            }

            return ISO.`32000`.Page(
                mediaBox: page.mediaBox,
                contents: page.contents,
                annotations: newAnnotations
            )
        }
    }
}

extension PDF.Render {

    public mutating func measure<Failure: Swift.Error>(
        _ work: (inout PDF.Render) throws(Failure) -> Void
    ) throws(Failure) -> ISO.`32000`.UserSpace.Height {
        let saved = self
        mode.measurement = true
        mode.breaks = 0
        let startY = layout.box.lly
        try work(&self)
        let endY = layout.box.lly
        let breaks = mode.breaks
        let measuredHeight: ISO.`32000`.UserSpace.Height
        if breaks == 0 {
            measuredHeight = height(endY - startY)
        } else {

            var total = height(layout.maxY - startY) + height(endY - layout.initial.lly)
            for _ in 1..<breaks {
                total += height(layout.maxY - layout.initial.lly)
            }
            measuredHeight = total
        }
        self = saved
        return measuredHeight
    }
}

extension PDF.Render {

    internal mutating func setFillColor(_ color: ISO.`32000`.Color) {
        switch color {
        case .gray(let g):
            stream.setFillColorGray(g)

        case .rgb(let r, let g, let b):
            stream.setFillColorRGB(r: r, g: g, b: b)

        case .cmyk(let c, let m, let y, let k):
            stream.setFillColorCMYK(c: c, m: m, y: y, k: k)
        }
    }

    internal mutating func setStrokeColor(_ color: ISO.`32000`.Color) {
        switch color {
        case .gray(let g):
            stream.setStrokeColorGray(g)

        case .rgb(let r, let g, let b):
            stream.setStrokeColorRGB(r: r, g: g, b: b)

        case .cmyk(let c, let m, let y, let k):
            stream.setStrokeColorCMYK(c: c, m: m, y: y, k: k)
        }
    }
}

extension PDF.Render {

    public mutating func text(_ content: borrowing String) throws(PDF.Render.Text.Error) {
        let copy = copy content
        let run = try Self.Run(
            encoding: copy,
            font: style.font,
            size: style.size,
            color: style.color,
            markup: style.markup,
            rise: style.rise,
            uri: link.url
        )
        append(inline: run)
    }

    public static func _pushBlock(
        _ context: inout Self,
        role: Renderer.Document.Semantic.Block?,
        style: Renderer.Document.Style
    ) {
        context.flush.inline()
        context.scopes.append(context.savedScope())
        context.apply(style)

        guard let role else { return }
        switch role {
        case .heading(let level):
            let headingSize: Double =
                switch level {
                case 1: 24
                case 2: 20
                case 3: 16
                case 4: 14
                case 5: 12
                default: 11
                }
            context.style.size = ISO.`32000`.UserSpace.Size<1>(headingSize)
            context.style.font = context.style.font.bold
            if context.lastY != nil {
                context.advance(ISO.`32000`.UserSpace.Height.quantized(headingSize * 0.5))
            }

        case .paragraph:
            if context.lastY != nil {
                context.advance(context.style.line.height * 0.5)
            }

        case .blockquote:
            context.layout.box.llx += ISO.`32000`.UserSpace.Width(20)
            context.style.color = .gray(0.4)

        case .pre:
            context.style.font = .courier
            context.mode.preformatted = true

        case .section, .table, .row, .cell:
            break
        }
    }

    public static func _popBlock(_ context: inout Self) {
        context.flush.inline()
        if let saved = context.scopes.popLast() {
            context.restore(saved)
        }
    }

    public static func _pushInline(
        _ context: inout Self,
        role: Renderer.Document.Semantic.Inline?,
        style: Renderer.Document.Style
    ) {
        context.scopes.append(context.savedScope())
        context.apply(style)

        guard let role else { return }
        switch role {
        case .emphasis:
            context.style.font = context.style.font.italic

        case .strong:
            context.style.font = context.style.font.bold

        case .code:
            context.style.font = .courier
        }
    }

    public static func _popInline(_ context: inout Self) {
        if let saved = context.scopes.popLast() {
            context.restore(saved)
        }
    }

    public static func _pushList(_ context: inout Self, _ list: PDF.Render.List) {
        context.flush.inline()
        context.scopes.append(context.savedScope())
        context.push(list: list)
        context.layout.box.llx += ISO.`32000`.UserSpace.Width(20)
    }

    public static func _popList(_ context: inout Self) {
        context.flush.inline()
        _ = context.list.stack.popLast()
        if let saved = context.scopes.popLast() {
            context.restore(saved)
        }
    }

    public static func _pushItem(_ context: inout Self) {
        context.flush.inline()
        let marker = context.marker()
        let markerX = context.layout.box.llx - ISO.`32000`.UserSpace.Width(15)
        context.list.marker = (marker: marker, x: markerX)
    }

    public static func _popItem(_ context: inout Self) {
        context.flush.inline()
    }

    public mutating func image(source: String, alt: String) throws(PDF.Render.Text.Error) {
        flush.inline()
        let run = try Self.Run(
            encoding: alt.isEmpty ? "[image]" : "[\(alt)]",
            font: style.font.italic,
            size: style.size,
            color: .gray(0.5)
        )
        append(inline: run)
        flush.inline()
    }

    public static func _pushLink(_ context: inout Self, destination: borrowing String) {
        let copy = copy destination
        context.scopes.append(context.savedScope())
        context.style.markup = .underline
        context.style.color = .rgb(r: 0, g: 0, b: 0.8)
        context.link.url = copy
    }

    public static func _popLink(_ context: inout Self) {
        if let saved = context.scopes.popLast() {
            context.restore(saved)
        }
    }

}

extension PDF.Render {

    private func savedScope() -> Scope {
        Scope(
            style: style,
            llx: layout.box.llx,
            preformatted: mode.preformatted,
            nowrap: mode.nowrap,
            uri: link.url
        )
    }

    private mutating func restore(_ scope: Scope) {
        style = scope.style
        layout.box.llx = scope.llx
        mode.preformatted = scope.preformatted
        mode.nowrap = scope.nowrap
        link.url = scope.uri
    }
}

extension PDF.Render {

    private mutating func apply(_ style: Renderer.Document.Style) {
        if let size = style.font.size {
            self.style.size = ISO.`32000`.UserSpace.Size<1>(Double(size))
        }
        if let weight = style.font.weight {
            switch weight {
            case .bold:
                self.style.font = self.style.font.bold

            case .normal:
                self.style.font = self.style.font.regular
            }
        }
        if let color = style.color {
            self.style.color = ISO.`32000`.Color(color)
        }
    }
}
