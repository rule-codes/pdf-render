import Layout
import PDF_Rendering_Test_Support
import Test_Snapshot
import Testing
import Tests_Inline_Snapshot

@Suite
struct PreviewCopyPasteSnapshotTests {
}

extension PreviewCopyPasteSnapshotTests {
    @Suite struct Snapshot {}
}

extension PreviewCopyPasteSnapshotTests.Snapshot {
    @Test
    func `space bytes in content stream`() throws {
        let document = try ISO.`32000`.Document(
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

        snapshot(as: .pdf, named: "preview-space-check") { document }
    }

    @Test
    func `paragraph wrapping`() throws {
        let document = try ISO.`32000`.Document(
            configuration: .init(
                version: .v2_0,
                info: .init(
                    title: "Paragraph Wrapping Test",
                    author: "swift-pdf-rendering"
                )
            )
        ) {
            ISO.`32000`.Text("The quick brown fox jumps over the lazy dog. This sentence wraps.")
        }

        snapshot(as: .pdf, named: "preview-paragraph-wrapping") { document }
    }

    @Test
    func `multiple words emission`() throws {
        let document = try ISO.`32000`.Document(
            configuration: .init(
                version: .v2_0,
                info: .init(
                    title: "Multiple Words Test",
                    author: "swift-pdf-rendering"
                )
            )
        ) {
            ISO.`32000`.Text("certain confidential and proprietary")
        }

        snapshot(as: .pdf, named: "preview-multiple-words") { document }
    }

    @Test
    func `forced line wrapping`() throws {
        let document = try ISO.`32000`.Document(
            configuration: .init(
                margins: ISO.`32000`.EdgeInsets(top: 72, leading: 220, bottom: 72, trailing: 220),
                version: .v2_0,
                info: .init(
                    title: "Forced Wrapping Test",
                    author: "swift-pdf-rendering"
                )
            )
        ) {
            ISO.`32000`.Text("The quick brown fox jumps over the lazy dog.")
        }

        snapshot(as: .pdf, named: "preview-forced-wrapping") { document }
    }
}
