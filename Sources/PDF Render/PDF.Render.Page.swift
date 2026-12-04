import Geometry
import ISO_32000
import Property

extension PDF.Render {

    public enum Page {}

    public var page: Property<Page, Self> {
        get { Property(self) }
        _modify {
            var property = Property<Page, Self>(self)
            defer { self = property.base }
            yield &property
        }
    }
}

extension Property where Tag == PDF.Render.Page, Base == PDF.Render {

    public mutating func new() {
        if base.mode.measurement {
            base.mode.breaks += 1
            base.layout.box.lly = base.layout.initial.lly
            return
        }

        base.flush.text()

        let currentStream = ISO.`32000`.Content.Stream(
            data: base.stream.data,
            fontsUsed: base.stream.fontsUsed,
            imagesUsed: base.stream.imagesUsed
        )
        let page = ISO.`32000`.Page(
            mediaBox: base.paper,
            contentStream: currentStream,
            annotations: base.annotations
        )
        base.finished.append(page)

        base.stream = .init()
        base.annotations = []

        base.layout.box.lly = base.layout.initial.lly
    }

    @discardableResult
    public mutating func ensure(height: ISO.`32000`.UserSpace.Height) -> Bool {
        if exceeds(adding: height) {
            new()
            return true
        }
        return false
    }

    public func exceeds(adding height: ISO.`32000`.UserSpace.Height) -> Bool {
        base.layout.box.lly + height > base.layout.maxY
    }

    public var isEmpty: Bool {
        base.stream.data.isEmpty
            && !base.text.blockOpen
            && base.inline.runs.isEmpty
    }
}
