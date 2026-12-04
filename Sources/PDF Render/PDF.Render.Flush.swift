import Property

extension PDF.Render {

    public enum Flush {}

    public var flush: Property<Flush, Self> {
        get { Property(self) }
        _modify {
            var property = Property<Flush, Self>(self)
            defer { self = property.base }
            yield &property
        }
    }
}

extension Property where Tag == PDF.Render.Flush, Base == PDF.Render {

    public mutating func inline() {
        guard !base.inline.runs.isEmpty else { return }
        let runs = base.inline.runs
        base.inline.runs.removeAll(keepingCapacity: true)
        PDF.Render.Run.renderRuns(runs, context: &base)
    }

    public mutating func text() {
        guard base.text.blockOpen else { return }
        base.stream.endText()
        base.text.blockOpen = false
        base.text.font = nil
        base.text.size = nil
        base.text.color = nil
        base.text.position = nil
    }
}
