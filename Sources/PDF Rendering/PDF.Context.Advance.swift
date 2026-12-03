import Geometry
import Layout
import ISO_32000
import Property

extension ISO.`32000`.Context {

    public enum Advance {}

    public var advance: Property<Advance, Self> {
        get { Property(self) }
        _modify {
            var property = Property<Advance, Self>(self)
            defer { self = property.base }
            yield &property
        }
    }
}

extension Property where Tag == ISO.`32000`.Context.Advance, Base == ISO.`32000`.Context {

    public mutating func callAsFunction(_ amount: ISO.`32000`.UserSpace.Height) {
        base.layout.box.lly += amount
    }

    public mutating func line() {
        base.layout.box.lly += base.style.line.height
    }

    public mutating func x(_ amount: ISO.`32000`.UserSpace.Width) {
        base.layout.box.llx += amount
    }
}
