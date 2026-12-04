import ISO_32000
import Layout
extension ISO.`32000`.TH {

    public func callAsFunction<Content: PDF.Render.View>(
        width: ISO.`32000`.UserSpace.Width,
        height: ISO.`32000`.UserSpace.Height,
        fill: ISO.`32000`.Color? = nil,
        stroke: PDF.Render.Stroke? = nil,
        @Renderer.Document.Builder _ content: () -> Content
    ) -> some PDF.Render.View {
        PDF.Render.Element(tag: self) {
            Pair(
                PDF.Render.Rectangle(width: width, height: height, fill: fill, stroke: stroke),
                content()
            )
        }
    }
}
