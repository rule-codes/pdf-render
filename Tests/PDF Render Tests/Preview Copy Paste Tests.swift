import Binary
import Byte
import Foundation
import ISO_32000
import Testing

@testable import PDF_Render

enum `Preview Copy Paste Tests` {}

extension `Preview Copy Paste Tests` {
    @Suite
    struct `Preview Copy-Paste Tests` {

        @Test
        func `Verify space bytes in content stream`() throws {
            let pdfDocument = try ISO.`32000`.Document(
                configuration: .init(
                    version: .v2_0,
                    info: .init(
                        title: "Space Check Test",
                        author: "swift-pdf-rendering"
                    )
                )
            ) {
                ISO.`32000`.Text("hello world")
            }

            let pdfBytes = try [Byte](pdfDocument)

            let pdfString = String(decoding: pdfBytes, as: UTF8.self)

            let hasLiteralSpace = pdfString.contains("(hello world)")
            let hasSeparateWords = pdfString.contains("(hello)") && pdfString.contains("(world)")

            print("PDF contains '(hello world)' with literal space: \(hasLiteralSpace)")
            print("PDF contains separate '(hello)' and '(world)': \(hasSeparateWords)")

            if let streamStart = pdfString.range(of: "stream\n"),
                let streamEnd = pdfString.range(of: "\nendstream")
            {
                let stream = pdfString[streamStart.upperBound..<streamEnd.lowerBound]
                print("\n--- Content Stream ---")
                print(stream.prefix(500))
                print("--- End ---\n")
            }
        }

        @Test
        func `Verify paragraph wrapping`() throws {
            let testParagraph = "The quick brown fox jumps over the lazy dog. This sentence wraps."

            let pdfDocument = try ISO.`32000`.Document(
                configuration: .init(
                    version: .v2_0,
                    info: .init(
                        title: "Paragraph Wrapping Test",
                        author: "swift-pdf-rendering"
                    )
                )
            ) {
                ISO.`32000`.Text(testParagraph)
            }

            let pdfBytes = try [Byte](pdfDocument)

            let pdfString = String(decoding: pdfBytes, as: UTF8.self)
            if let streamStart = pdfString.range(of: "stream\n"),
                let streamEnd = pdfString.range(of: "\nendstream")
            {
                let stream = String(pdfString[streamStart.upperBound..<streamEnd.lowerBound])

                var tjCount = 0
                var rest = stream[...]
                while let found = rest.range(of: " Tj") {
                    tjCount += 1
                    rest = rest[found.upperBound...]
                }
                print("Number of Tj operators: \(tjCount)")

                let hasSpaceInStrings = stream.contains("( ") || stream.contains(" )")
                print("Has spaces in text strings: \(hasSpaceInStrings)")
            }
        }

        @Test
        func `Multiple words emission patterns`() throws {

            let shortPhrase = "certain confidential and proprietary"

            let pdfDocument = try ISO.`32000`.Document(
                configuration: .init(
                    version: .v2_0,
                    info: .init(
                        title: "Multiple Words Test",
                        author: "swift-pdf-rendering"
                    )
                )
            ) {
                ISO.`32000`.Text(shortPhrase)
            }

            let pdfBytes = try [Byte](pdfDocument)

            let pdfString = String(decoding: pdfBytes, as: UTF8.self)

            let wordsInSingleTj = pdfString.contains("(certain confidential and proprietary)")
            let wordsWithSpaces = pdfString.contains("certain") && pdfString.contains("confidential")

            print("All words in single Tj: \(wordsInSingleTj)")
            print("Contains individual words: \(wordsWithSpaces)")

            if let streamStart = pdfString.range(of: "stream\n"),
                let streamEnd = pdfString.range(of: "\nendstream")
            {
                let stream = String(pdfString[streamStart.upperBound..<streamEnd.lowerBound])
                print("\n--- Content Stream ---")
                print(stream)
                print("--- End ---\n")

                let lines = stream.split(separator: "\n")
                let tjLines = lines.filter { $0.contains("Tj") }
                print("Tj operations found: \(tjLines.count)")
                for line in tjLines {
                    print("  \(line)")
                }
            }
        }

        @Test
        func `Forced line wrapping`() throws {

            let testText = "The quick brown fox jumps over the lazy dog."

            let pdfDocument = try ISO.`32000`.Document(
                configuration: .init(
                    margins: ISO.`32000`.UserSpace.Insets(top: 72, leading: 220, bottom: 72, trailing: 220),
                    version: .v2_0,
                    info: .init(
                        title: "Forced Wrapping Test",
                        author: "swift-pdf-rendering"
                    )
                )
            ) {
                ISO.`32000`.Text(testText)
            }

            let pdfBytes = try [Byte](pdfDocument)

            let pdfString = String(decoding: pdfBytes, as: UTF8.self)

            if let streamStart = pdfString.range(of: "stream\n"),
                let streamEnd = pdfString.range(of: "\nendstream")
            {
                let stream = String(pdfString[streamStart.upperBound..<streamEnd.lowerBound])
                print("\n--- Content Stream (forced wrap) ---")
                print(stream)
                print("--- End ---\n")

                let lines = stream.split(separator: "\n")
                let tjLines = lines.filter { $0.contains("Tj") }
                print("Tj operations found: \(tjLines.count)")
                for line in tjLines {
                    print("  \(line)")
                }

                let tdLines = lines.filter { $0.contains("Td") }
                print("Td operations found: \(tdLines.count)")
                for line in tdLines {
                    print("  \(line)")
                }
            }
        }
    }
}
