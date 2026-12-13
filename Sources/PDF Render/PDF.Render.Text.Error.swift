extension PDF.Render.Text {

    public enum Error: Swift.Error, Sendable, Equatable {

        case unencodable([Unicode.Scalar])
    }
}
