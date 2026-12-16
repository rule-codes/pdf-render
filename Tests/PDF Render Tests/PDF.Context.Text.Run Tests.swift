import Byte
import ISO_32000
import Space
import Testing

@testable import PDF_Render

@Suite
struct `PDF.Context.Text.Run Tests` {

    @Test
    func `Encoding init throws naming each unencodable character once`() {
        #expect(throws: PDF.Render.Text.Error.unencodable(["П", "р", "и", "в", "е", "т"])) {
            try PDF.Render.Run(
                encoding: "Привет, Привет",
                font: .helvetica,
                size: 12,
                color: .black
            )
        }
    }

    @Test
    func `Encoding init accepts WinAnsi, fallback and control characters`() throws {
        let text = "Café “quoted” — ok\n"
        let run = try PDF.Render.Run(
            encoding: text,
            font: .helvetica,
            size: 12,
            color: .black
        )
        #expect(run.bytes == (try [Byte](winAnsi: text, fallback: .enabled, controls: .preserved)))
        #expect(!run.bytes.contains(Byte(bitPattern: 0x3F)))
    }

    @Test
    func `Encoding init throws for a ZapfDingbats character`() {
        #expect(throws: PDF.Render.Text.Error.unencodable(["✈"])) {
            try PDF.Render.Run(encoding: "fly ✈", font: .helvetica, size: 12, color: .black)
        }
    }

    @Test
    func `Throwing runs throw for Chinese text`() throws {
        #expect(throws: PDF.Render.Text.Error.unencodable(["中", "文"])) {
            try PDF.Render.Run.runs(
                encoding: "a 中文 ✓",
                font: .helvetica,
                size: 12,
                color: .black
            )
        }
    }

    @Test
    func `Throwing runs accept ZapfDingbats characters`() throws {
        let runs = try PDF.Render.Run.runs(
            encoding: "fly ✈",
            font: .helvetica,
            size: 12,
            color: .black
        )
        #expect(runs.count == 2)
        #expect(runs.last?.font == .zapfDingbats)
    }

    @Test
    func `A text view with unencodable characters throws when rendered`() {
        var context = PDF.Render(
            x: 72,
            y: 72,
            availableWidth: 400,
            availableHeight: 700,
            paper: .letter
        )
        #expect(throws: PDF.Render.Text.Error.unencodable(["Ж"])) {
            try ISO.`32000`.Text._render(ISO.`32000`.Text("aЖb"), context: &context)
        }
    }

    @Test
    func `A document whose text cannot be encoded throws`() {
        #expect(throws: PDF.Render.Text.Error.unencodable(["中", "文"])) {
            try ISO.`32000`.Document { ISO.`32000`.Text("中文") }
        }
    }

    @Test
    func `Actual text classifies octets of 0x80 and above without trapping`() throws {
        let run = try PDF.Render.Run(
            encoding: "a €  ÿ é",
            font: .helvetica,
            size: 12,
            color: .black
        )
        #expect(run.bytes.contains(Byte(bitPattern: 0x80)))
        #expect(run.bytes.contains(Byte(bitPattern: 0xFF)))
        #expect(PDF.Render.Run.buildActualText(from: [run]) == "a € ÿ é")
    }
}
