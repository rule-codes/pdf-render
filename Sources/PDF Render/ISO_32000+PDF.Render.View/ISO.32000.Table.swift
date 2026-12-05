import ISO_32000
import ISO_32000_3_Terms_and_definitions
public import Layout
extension ISO.`32000`.Table {

    public func callAsFunction<Content: PDF.Render.View>(
        @Renderer.Document.Builder _ content: () -> Content
    ) -> PDF.Render.Element<Self, Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack<Content>> {
        PDF.Render.Element(tag: self) {
            Layout<Double, ISO_32000_3_Terms_and_definitions::UserSpace>.Stack(spacing: 0, content)
        }
    }
}
