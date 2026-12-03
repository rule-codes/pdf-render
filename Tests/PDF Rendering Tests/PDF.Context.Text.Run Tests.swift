import Byte
import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

@Suite
struct `PDF.Context.Text.Run Tests` {

    @Test
    func `Encoding init throws naming each unencodable character once`() {
        #expect(throws: ISO.`32000`.Context.Text.Error.unencodable(["П", "р", "и", "в", "е", "т"])) {
            try ISO.`32000`.Context.Text.Run(
                encoding: "Привет, Привет",
                font: .helvetica,
                fontSize: 12,
                color: .black
            )
        }
    }

    @Test
    func `Encoding init accepts WinAnsi, fallback and control characters`() throws {
        let text = "Café “quoted” — ok\n"
        let run = try ISO.`32000`.Context.Text.Run(
            encoding: text,
            font: .helvetica,
            fontSize: 12,
            color: .black
        )
        #expect(run.bytes == (try [Byte](winAnsi: text, withFallback: true, preservingControlChars: true)))
        #expect(!run.bytes.contains(Byte(bitPattern: 0x3F)))
    }

    @Test
    func `Encoding init throws for a ZapfDingbats character`() {
        #expect(throws: ISO.`32000`.Context.Text.Error.unencodable(["✈"])) {
            try ISO.`32000`.Context.Text.Run(encoding: "fly ✈", font: .helvetica, fontSize: 12, color: .black)
        }
    }

    @Test
    func `Throwing runs throw for Chinese text`() throws {
        #expect(throws: ISO.`32000`.Context.Text.Error.unencodable(["中", "文"])) {
            try ISO.`32000`.Context.Text.Run.runs(
                encoding: "a 中文 ✓",
                font: .helvetica,
                fontSize: 12,
                color: .black
            )
        }
    }

    @Test
    func `Throwing runs accept ZapfDingbats characters`() throws {
        let runs = try ISO.`32000`.Context.Text.Run.runs(
            encoding: "fly ✈",
            font: .helvetica,
            fontSize: 12,
            color: .black
        )
        #expect(runs.count == 2)
        #expect(runs.last?.font == .zapfDingbats)
    }

    @Test
    func `A text view with unencodable characters throws when rendered`() {
        var context = ISO.`32000`.Context(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            mediaBox: .letter
        )
        #expect(throws: ISO.`32000`.Context.Text.Error.unencodable(["Ж"])) {
            try ISO.`32000`.Text._render(ISO.`32000`.Text("aЖb"), context: &context)
        }
    }

    @Test
    func `A document whose text cannot be encoded throws`() {
        #expect(throws: ISO.`32000`.Context.Text.Error.unencodable(["中", "文"])) {
            try ISO.`32000`.Document { ISO.`32000`.Text("中文") }
        }
    }
}
