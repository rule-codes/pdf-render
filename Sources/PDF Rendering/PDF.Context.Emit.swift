import Byte
import Geometry
import ISO_32000
import Property

extension ISO.`32000`.Context {

    public enum Emit {}

    public var emit: Property<Emit, Self> {
        get { Property(self) }
        _modify {
            var property = Property<Emit, Self>(self)
            defer { self = property.base }
            yield &property
        }
    }
}

extension Property where Tag == ISO.`32000`.Context.Emit, Base == ISO.`32000`.Context {

    public mutating func text(
        _ bytes: [Byte],
        at position: ISO.`32000`.UserSpace.Coordinate,
        font: ISO.`32000`.Font,
        size: ISO.`32000`.UserSpace.Size<1>,
        color: ISO.`32000`.Color
    ) {
        guard !base.mode.measurement else { return }

        let pdfY = base.pageTop - (position.y - ISO.`32000`.UserSpace.Y.zero)
        let pdfPosition = ISO.`32000`.UserSpace.Coordinate(x: position.x, y: pdfY)

        if !base.text.blockOpen {
            base.currentPageBuilder.beginText()
            base.text.blockOpen = true
            base.text.position = nil
        }

        if base.text.color != color {
            base.setFillColor(color)
            base.text.color = color
        }

        if base.text.font != font || base.text.fontSize != size {
            base.currentPageBuilder.setFont(font, size: size)
            base.text.font = font
            base.text.fontSize = size
        }

        if let lastPos = base.text.position {
            base.currentPageBuilder.moveText(
                dx: pdfPosition.x - lastPos.x,
                dy: pdfPosition.y - lastPos.y
            )
        } else {
            base.currentPageBuilder.moveText(
                dx: pdfPosition.x - .zero,
                dy: pdfPosition.y - .zero
            )
        }
        base.text.position = pdfPosition

        base.currentPageBuilder.showText(bytes)
    }

    public mutating func text(
        _ text: String,
        at position: ISO.`32000`.UserSpace.Coordinate,
        font: ISO.`32000`.Font,
        size: ISO.`32000`.UserSpace.Size<1>,
        color: ISO.`32000`.Color
    ) throws(ISO.`32000`.Context.Text.Error) {
        let bytes: [Byte]
        do throws(ISO.`32000`.Unencodable) {
            bytes = try [Byte](winAnsi: text, withFallback: true)
        } catch {
            throw .unencodable(error.scalars)
        }
        self.text(
            bytes,
            at: position,
            font: font,
            size: size,
            color: color
        )
    }

    public mutating func line(
        from: ISO.`32000`.UserSpace.Coordinate,
        to: ISO.`32000`.UserSpace.Coordinate,
        color: ISO.`32000`.Color,
        width: ISO.`32000`.UserSpace.Width
    ) {
        guard !base.mode.measurement else { return }

        base.flush.text()

        let pdfFromY = base.pageTop - (from.y - ISO.`32000`.UserSpace.Y.zero)
        let pdfToY = base.pageTop - (to.y - ISO.`32000`.UserSpace.Y.zero)

        base.setStrokeColor(color)

        base.currentPageBuilder.setLineWidth(width)
        base.currentPageBuilder.moveTo(x: from.x, y: pdfFromY)
        base.currentPageBuilder.lineTo(x: to.x, y: pdfToY)
        base.currentPageBuilder.stroke()
    }

    public mutating func rectangle(
        _ rect: ISO.`32000`.UserSpace.Rectangle,
        fill: ISO.`32000`.Color?,
        stroke: ISO.`32000`.Stroke?
    ) {
        guard !base.mode.measurement else { return }

        base.flush.text()

        let pdfLly = base.pageTop - (rect.lly + rect.height - ISO.`32000`.UserSpace.Y.zero)

        if let fill {
            base.setFillColor(fill)
        }

        if let stroke {
            base.setStrokeColor(stroke.color)
            base.currentPageBuilder.setLineWidth(stroke.width)
        }

        base.currentPageBuilder.rectangle(
            x: rect.llx,
            y: pdfLly,
            width: rect.width,
            height: rect.height
        )

        if fill != nil && stroke != nil {
            base.currentPageBuilder.fillAndStroke()
        } else if fill != nil {
            base.currentPageBuilder.fill()
        } else if stroke != nil {
            base.currentPageBuilder.stroke()
        }
    }

    public mutating func image(
        _ image: ISO.`32000`.Image,
        in rect: ISO.`32000`.UserSpace.Rectangle
    ) {
        guard !base.mode.measurement else { return }

        base.flush.text()

        let pdfLly = base.pageTop - (rect.lly + rect.height - ISO.`32000`.UserSpace.Y.zero)

        let pdfRect = ISO.`32000`.UserSpace.Rectangle(
            x: rect.llx,
            y: pdfLly,
            width: rect.width,
            height: rect.height
        )

        base.currentPageBuilder.drawImage(image, in: pdfRect)
    }

    public mutating func circle(
        center: ISO.`32000`.UserSpace.Coordinate,
        radius: ISO.`32000`.UserSpace.Length,
        fill: ISO.`32000`.Color?,
        stroke: ISO.`32000`.Color?,
        strokeWidth: ISO.`32000`.UserSpace.Width = .init(1)
    ) {
        guard !base.mode.measurement else { return }

        base.flush.text()

        let pdfCenterY = base.pageTop - (center.y - ISO.`32000`.UserSpace.Y.zero)
        let pdfCenter = ISO.`32000`.UserSpace.Point(
            x: center.x,
            y: pdfCenterY
        )
        let circle = ISO.`32000`.UserSpace.Circle(
            center: pdfCenter,
            radius: radius
        )

        if let fill {
            base.setFillColor(fill)
        }

        if let stroke {
            base.setStrokeColor(stroke)
            base.currentPageBuilder.setLineWidth(strokeWidth)
        }

        base.currentPageBuilder.circle(circle)

        if fill != nil && stroke != nil {
            base.currentPageBuilder.fillAndStroke()
        } else if fill != nil {
            base.currentPageBuilder.fill()
        } else if stroke != nil {
            base.currentPageBuilder.stroke()
        }
    }
}
