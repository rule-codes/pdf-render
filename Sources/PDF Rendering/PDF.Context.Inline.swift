extension ISO.`32000`.Context {

    public struct Inline: Sendable {

        public var runs: [ISO.`32000`.Context.Text.Run] = []
        public init() {}
    }
}

extension ISO.`32000`.Context.Inline {

    public var hasRuns: Bool { !runs.isEmpty }
}
