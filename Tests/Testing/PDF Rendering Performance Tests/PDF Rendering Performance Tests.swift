import Binary
import Byte
import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

extension ISO.`32000` {
    #Tests
}

extension ISO.`32000`.Test.Performance {

    @Test(.timed(iterations: 100, warmup: 10))
    func `render short text`() throws {
        var context = createContext()
        let text = ISO.`32000`.Text("Hello World")
        try ISO.`32000`.Text._render(text, context: &context)
    }

    @Test(.timed(iterations: 100, warmup: 10))
    func `render medium text`() throws {
        var context = createContext()
        let content = String(repeating: "Lorem ipsum dolor sit amet. ", count: 4)
        let text = ISO.`32000`.Text(content)
        try ISO.`32000`.Text._render(text, context: &context)
    }

    @Test(.timed(iterations: 50, warmup: 5))
    func `render long text`() throws {
        var context = createContext()
        let content = String(
            repeating: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. ",
            count: 18
        )
        let text = ISO.`32000`.Text(content)
        try ISO.`32000`.Text._render(text, context: &context)
    }

    @Test(.timed(iterations: 10, warmup: 2))
    func `render very long text`() throws {
        var context = createContext()
        let content = String(
            repeating:
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore. ",
            count: 100
        )
        let text = ISO.`32000`.Text(content)
        try ISO.`32000`.Text._render(text, context: &context)
    }

    @Test(.timed(iterations: 1000, warmup: 100))
    func `Text.Run encoding short`() {
        let _ = ISO.`32000`.Context.Text.Run(
            text: "Hello World",
            font: .helvetica,
            fontSize: 12,
            color: .black
        )
    }

    @Test(.timed(iterations: 500, warmup: 50))
    func `Text.Run encoding medium`() {
        let content = String(repeating: "Lorem ipsum dolor sit amet. ", count: 4)
        let _ = ISO.`32000`.Context.Text.Run(
            text: content,
            font: .helvetica,
            fontSize: 12,
            color: .black
        )
    }

    @Test(.timed(iterations: 100, warmup: 10))
    func `Text.Run encoding long`() {
        let content = String(
            repeating: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. ",
            count: 18
        )
        let _ = ISO.`32000`.Context.Text.Run(
            text: content,
            font: .helvetica,
            fontSize: 12,
            color: .black
        )
    }

    @Test(.timed(iterations: 100, warmup: 10))
    func `document with 1 text element`() throws {
        let doc = try ISO.`32000`.Document {
            ISO.`32000`.Text("Hello, World!")
        }
        _ = try [Byte](doc)
    }

    @Test(.timed(iterations: 50, warmup: 5))
    func `document with 10 text elements`() throws {
        let doc = try ISO.`32000`.Document {
            (0..<10).forEach { i in
                ISO.`32000`.Text("This is paragraph \(i) with some content.")
            }
        }
        _ = try [Byte](doc)
    }

    @Test(.timed(iterations: 10, warmup: 2))
    func `document with 100 text elements`() throws {
        let doc = try ISO.`32000`.Document {
            (0..<100).forEach { i in
                ISO.`32000`.Text("This is paragraph \(i) with some content to make it longer.")
            }
        }
        _ = try [Byte](doc)
    }

    @Test(.timed(iterations: 500, warmup: 50))
    func `throughput single document with 18 paragraphs`() throws {
        let doc = try ISO.`32000`.Document {
            ISO.`32000`.Text("Document")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
            ISO.`32000`.Text("This is a test paragraph with some content.")
        }
        _ = try [Byte](doc)
    }

    @Test(.timed(iterations: 5, warmup: 2))
    func `large document HexaPDF comparison`() throws {
        let paragraph =
            "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris. "
        let fullText = String(repeating: paragraph, count: 3700)
        let doc = try ISO.`32000`.Document {
            ISO.`32000`.Text(fullText)
        }
        _ = try [Byte](doc)
    }

    @Test(.timed(iterations: 100, warmup: 10))
    func `render 10 runs`() {
        let runs = createRuns(count: 10)
        var context = createContext()
        ISO.`32000`.Context.Text.Run.renderRuns(runs, context: &context)
    }

    @Test(.timed(iterations: 20, warmup: 5))
    func `render 100 runs`() {
        let runs = createRuns(count: 100)
        var context = createContext()
        ISO.`32000`.Context.Text.Run.renderRuns(runs, context: &context)
    }

    @Test(.timed(iterations: 5, warmup: 2))
    func `render 500 runs`() {
        let runs = createRuns(count: 500)
        var context = createContext()
        ISO.`32000`.Context.Text.Run.renderRuns(runs, context: &context)
    }
}

private func createContext() -> ISO.`32000`.Context {
    ISO.`32000`.Context(
        mediaBox: .letter,
        margins: ISO.`32000`.EdgeInsets(top: 72, leading: 72, bottom: 72, trailing: 72)
    )
}

private func createRuns(count: Int) -> [ISO.`32000`.Context.Text.Run] {
    (0..<count).map { i in
        ISO.`32000`.Context.Text.Run(
            text: "This is paragraph \(i) with some content to make it realistic.",
            font: .helvetica,
            fontSize: 12,
            color: .black
        )
    }
}
