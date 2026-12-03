import ISO_32000
public import Layout
public import ISO_32000

extension ISO.`32000`.Table {

    public func callAsFunction<Content: ISO.`32000`.View>(
        @ISO.`32000`.Builder _ content: () -> Content
    ) -> ISO.`32000`.Element<Self, ISO.`32000`.Stack<Content>> {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(spacing: 0, content)
        }
    }
}

extension ISO.`32000`.Table.Row {

    public func callAsFunction<Content: ISO.`32000`.View>(
        @ISO.`32000`.Builder _ content: () -> Content
    ) -> ISO.`32000`.Element<Self, ISO.`32000`.Stack<Content>> {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(.horizontal, content)
        }
    }

    public func callAsFunction<Data: RandomAccessCollection, Content: ISO.`32000`.View>(
        _ data: Data,
        @ISO.`32000`.Builder content: (Data.Element) -> Content
    ) -> ISO.`32000`.Element<Self, ISO.`32000`.Stack<[Content]>> {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(.horizontal) {
                data.map(content)
            }
        }
    }
}

extension ISO.`32000`.TH {

    public func callAsFunction<Content: ISO.`32000`.View>(
        width: ISO.`32000`.UserSpace.Width,
        height: ISO.`32000`.UserSpace.Height,
        fill: ISO.`32000`.Color? = nil,
        stroke: ISO.`32000`.Stroke? = nil,
        @ISO.`32000`.Builder _ content: () -> Content
    ) -> some ISO.`32000`.View {
        ISO.`32000`.Element(tag: self) {
            Pair(
                ISO.`32000`.Rectangle(width: width, height: height, fill: fill, stroke: stroke),
                content()
            )
        }
    }
}

extension ISO.`32000`.TD {

    public func callAsFunction<Content: ISO.`32000`.View>(
        width: ISO.`32000`.UserSpace.Width,
        height: ISO.`32000`.UserSpace.Height,
        fill: ISO.`32000`.Color? = nil,
        stroke: ISO.`32000`.Stroke? = nil,
        @ISO.`32000`.Builder _ content: () -> Content
    ) -> some ISO.`32000`.View {
        ISO.`32000`.Element(tag: self) {
            Pair(
                ISO.`32000`.Rectangle(width: width, height: height, fill: fill, stroke: stroke),
                content()
            )
        }
    }
}

extension ISO.`32000`.Table.Header {

    public func callAsFunction<Content: ISO.`32000`.View>(
        @ISO.`32000`.Builder _ content: () -> Content
    ) -> ISO.`32000`.Element<Self, ISO.`32000`.Stack<Content>> {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(spacing: 0, content)
        }
    }

    public func callAsFunction<Data: RandomAccessCollection, Content: ISO.`32000`.View>(
        _ data: Data,
        @ISO.`32000`.Builder content: (Data.Element) -> Content
    ) -> some ISO.`32000`.View {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(spacing: 0) {
                ISO.`32000`.TR()(data, content: content)
            }
        }
    }
}

extension ISO.`32000`.Table.Body {

    public func callAsFunction<Content: ISO.`32000`.View>(
        @ISO.`32000`.Builder _ content: () -> Content
    ) -> ISO.`32000`.Element<Self, ISO.`32000`.Stack<Content>> {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(spacing: 0, content)
        }
    }

    public func callAsFunction<Data: RandomAccessCollection, Content: ISO.`32000`.View>(
        _ data: Data,
        @ISO.`32000`.Builder content: (Data.Element) -> Content
    ) -> some ISO.`32000`.View {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(spacing: 0) {
                data.map(content)
            }
        }
    }
}

extension ISO.`32000`.Table.Footer {

    public func callAsFunction<Content: ISO.`32000`.View>(
        @ISO.`32000`.Builder _ content: () -> Content
    ) -> ISO.`32000`.Element<Self, ISO.`32000`.Stack<Content>> {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(spacing: 0, content)
        }
    }

    public func callAsFunction<Data: RandomAccessCollection, Content: ISO.`32000`.View>(
        _ data: Data,
        @ISO.`32000`.Builder content: (Data.Element) -> Content
    ) -> some ISO.`32000`.View {
        ISO.`32000`.Element(tag: self) {
            ISO.`32000`.Stack(spacing: 0) {
                ISO.`32000`.TR()(data, content: content)
            }
        }
    }
}
