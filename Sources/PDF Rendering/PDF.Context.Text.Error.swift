extension ISO.`32000`.Context.Text {

    /// Why text could not be encoded for a run.
    public enum Error: Swift.Error, Sendable, Equatable {

        /// The text holds characters that the built-in encodings cannot hold:
        /// WinAnsi, the fallback map, and (for runs with symbol support) ZapfDingbats.
        /// Each character is listed once, in the order it first appears.
        case unencodable([Unicode.Scalar])
    }
}
