import ISO_32000
import ISO_32000_Shared
public import Layout
extension ISO.`32000`.Table.Row {

    public func callAsFunction<Content: PDF.Render.View>(
        @Renderer.Document.Builder _ content: () -> Content
    ) -> PDF.Render.Element<Self, Layout<Double, ISO_32000_Shared::UserSpace>.Stack<Content>> {
        PDF.Render.Element(tag: self) {
            Layout<Double, ISO_32000_Shared::UserSpace>.Stack(.horizontal, content)
        }
    }

    public func callAsFunction<Data: RandomAccessCollection, Content: PDF.Render.View>(
        _ data: Data,
        @Renderer.Document.Builder content: (Data.Element) -> Content
    ) -> PDF.Render.Element<Self, Layout<Double, ISO_32000_Shared::UserSpace>.Stack<[Content]>> {
        PDF.Render.Element(tag: self) {
            Layout<Double, ISO_32000_Shared::UserSpace>.Stack(.horizontal) {
                data.map(content)
            }
        }
    }
}
