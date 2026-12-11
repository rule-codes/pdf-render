import Byte
import Geometry
import ISO_32000
import Property

extension PDF.Render {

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

extension Property where Tag == PDF.Render.Emit, Base == PDF.Render {

    public mutating func text(
        _ bytes: [Byte],
        at position: ISO.`32000`.UserSpace.Coordinate,
        font: ISO.`32000`.Font,
        size: ISO.`32000`.UserSpace.Size<1>,
        color: ISO.`32000`.Color
    ) {
        guard !base.mode.measurement else { return }

        let pdfY = base.top - (position.y - ISO.`32000`.UserSpace.Y.zero)
        let pdfPosition = ISO.`32000`.UserSpace.Coordinate(x: position.x, y: pdfY)

        if !base.text.blockOpen {
            base.stream.beginText()
            base.text.blockOpen = true
            base.text.position = nil
        }

        if base.text.color != color {
            base.setFillColor(color)
            base.text.color = color
        }

        if base.text.font != font || base.text.size != size {
            base.stream.setFont(font, size: size)
            base.text.font = font
            base.text.size = size
        }

        if let lastPos = base.text.position {
            base.stream.moveText(
                dx: pdfPosition.x - lastPos.x,
                dy: pdfPosition.y - lastPos.y
            )
        } else {
            base.stream.moveText(
                dx: pdfPosition.x - .zero,
                dy: pdfPosition.y - .zero
            )
        }
        base.text.position = pdfPosition

        base.stream.showText(bytes)
    }

    public mutating func text(
        _ text: String,
        at position: ISO.`32000`.UserSpace.Coordinate,
        font: ISO.`32000`.Font,
        size: ISO.`32000`.UserSpace.Size<1>,
        color: ISO.`32000`.Color
    ) throws(PDF.Render.Text.Error) {
        let bytes: [Byte]
        do throws(ISO.`32000`.Unencodable) {
            bytes = try [Byte](winAnsi: text, fallback: .enabled)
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

        let pdfFromY = base.top - (from.y - ISO.`32000`.UserSpace.Y.zero)
        let pdfToY = base.top - (to.y - ISO.`32000`.UserSpace.Y.zero)

        base.setStrokeColor(color)

        base.stream.setLineWidth(width)
        base.stream.moveTo(x: from.x, y: pdfFromY)
        base.stream.lineTo(x: to.x, y: pdfToY)
        base.stream.stroke()
    }

    public mutating func rectangle(
        _ rect: ISO.`32000`.UserSpace.Rectangle,
        fill: ISO.`32000`.Color?,
        stroke: PDF.Render.Stroke?
    ) {
        guard !base.mode.measurement else { return }

        base.flush.text()

        let pdfLly = base.top - (rect.lly + rect.height - ISO.`32000`.UserSpace.Y.zero)

        if let fill {
            base.setFillColor(fill)
        }

        if let stroke {
            base.setStrokeColor(stroke.color)
            base.stream.setLineWidth(stroke.width)
        }

        base.stream.rectangle(
            x: rect.llx,
            y: pdfLly,
            width: rect.width,
            height: rect.height
        )

        if fill != nil && stroke != nil {
            base.stream.fillAndStroke()
        } else if fill != nil {
            base.stream.fill()
        } else if stroke != nil {
            base.stream.stroke()
        }
    }

    public mutating func image(
        _ image: ISO.`32000`.Image,
        in rect: ISO.`32000`.UserSpace.Rectangle
    ) {
        guard !base.mode.measurement else { return }

        base.flush.text()

        let pdfLly = base.top - (rect.lly + rect.height - ISO.`32000`.UserSpace.Y.zero)

        let pdfRect = ISO.`32000`.UserSpace.Rectangle(
            x: rect.llx,
            y: pdfLly,
            width: rect.width,
            height: rect.height
        )

        base.stream.drawImage(image, in: pdfRect)
    }

    public mutating func circle(
        center: ISO.`32000`.UserSpace.Coordinate,
        radius: ISO.`32000`.UserSpace.Length,
        fill: ISO.`32000`.Color?,
        stroke: ISO.`32000`.Color?,
        strokeWidth: ISO.`32000`.UserSpace.Width = .quantized(1)
    ) {
        guard !base.mode.measurement else { return }

        base.flush.text()

        let pdfCenterY = base.top - (center.y - ISO.`32000`.UserSpace.Y.zero)
        let pdfCenter = ISO.`32000`.UserSpace.Point(
            x: center.x,
            y: pdfCenterY
        )
        let circle: ISO.`32000`.UserSpace.Circle
        do throws(Magnitude<Double>.Error) {
            circle = try ISO.`32000`.UserSpace.Circle(center: pdfCenter, radius: radius)
        } catch {
            return
        }

        if let fill {
            base.setFillColor(fill)
        }

        if let stroke {
            base.setStrokeColor(stroke)
            base.stream.setLineWidth(strokeWidth)
        }

        base.stream.circle(circle)

        if fill != nil && stroke != nil {
            base.stream.fillAndStroke()
        } else if fill != nil {
            base.stream.fill()
        } else if stroke != nil {
            base.stream.stroke()
        }
    }
}
