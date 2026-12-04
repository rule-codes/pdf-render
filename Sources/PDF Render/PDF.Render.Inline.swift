extension PDF.Render {

    public struct Inline: Sendable {

        public var runs: [PDF.Render.Run] = []
        public init() {}
    }
}

extension PDF.Render.Inline {

    public var hasRuns: Bool { !runs.isEmpty }
}
