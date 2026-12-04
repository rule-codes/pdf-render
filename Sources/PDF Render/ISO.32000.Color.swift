import ISO_32000
import Renderer_Document

extension ISO.`32000`.Color {

    init(_ color: Renderer.Document.Style.Color) {
        self =
            switch color {
            case .black: .gray(0)
            case .red: .rgb(r: 0.8, g: 0, b: 0)
            case .blue: .rgb(r: 0, g: 0, b: 0.8)
            case .gray: .gray(0.5)
            }
    }
}
