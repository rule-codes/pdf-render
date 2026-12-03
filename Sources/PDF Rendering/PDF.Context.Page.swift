import Geometry
import ISO_32000
import Property

extension ISO.`32000`.Context {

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

extension Property where Tag == ISO.`32000`.Context.Page, Base == ISO.`32000`.Context {

    public mutating func new() {
        if base.mode.measurement {
            base.mode.pageBreaks += 1
            base.layout.box.lly = base.layout.initial.lly
            return
        }

        base.flush.text()

        let currentStream = ISO.`32000`.ContentStream(
            data: base.currentPageBuilder.data,
            fontsUsed: base.currentPageBuilder.fontsUsed,
            imagesUsed: base.currentPageBuilder.imagesUsed
        )
        let page = ISO.`32000`.Page(
            mediaBox: base.mediaBox,
            contentStream: currentStream,
            annotations: base.currentPageAnnotations
        )
        base.completedPages.append(page)

        base.currentPageBuilder = .init()
        base.currentPageAnnotations = []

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
        base.currentPageBuilder.data.isEmpty
            && !base.text.blockOpen
            && base.inline.runs.isEmpty
    }
}
