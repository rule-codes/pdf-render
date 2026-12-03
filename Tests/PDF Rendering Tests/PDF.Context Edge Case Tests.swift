import Layout
import PDF_Rendering_Test_Support
import ISO_32000
import Testing

@testable import PDF_Rendering

extension `PDF.Context Tests` {
    @Suite
    struct `Edge Case` {

        @Test
        func `Measure across a page boundary completes no real pages`() {
            var context = ISO.`32000`.Context(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 100,
                mediaBox: .letter
            )

            let measured = context.measure { context in

                context.page.ensure(height: 200)
            }

            #expect(context.completedPages.isEmpty)

            #expect(context.layout.box.lly == 72)

            #expect(context.mode.measurement == false)

            #expect(measured > 0)
        }

        @Test
        func `Nested measure preserves the outer measurement flag`() {
            var context = ISO.`32000`.Context(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 600,
                mediaBox: .letter
            )

            _ = context.measure { outer in
                _ = outer.measure { _ in }

                #expect(outer.mode.measurement == true)
            }

            #expect(context.mode.measurement == false)
        }

        @Test
        func `Horizontal row near the page bottom breaks once, not once per cell`() throws {
            var context = ISO.`32000`.Context(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                mediaBox: .letter,
                fontSize: 12,
                lineHeight: 1.0
            )

            context.advance(693)
            #expect(context.layout.box.lly == 765)

            let row = ISO.`32000`.Stack(.horizontal, spacing: 10) {
                ISO.`32000`.Text("Cell 1")
                ISO.`32000`.Text("Cell 2")
                ISO.`32000`.Text("Cell 3")
            }
            try ISO.`32000`.Stack._render(row, context: &context)

            #expect(context.completedPages.count == 1)
        }

        @Test
        func `Array-built horizontal row moves to the next page as a whole`() throws {
            var context = ISO.`32000`.Context(
                x: 72,
                y: 72,
                availableWidth: 400,
                availableHeight: 700,
                mediaBox: .letter,
                fontSize: 12,
                lineHeight: 1.0
            )

            context.advance(693)

            let labels = ["Cell 1", "Cell 2", "Cell 3"]
            let row = ISO.`32000`.Stack(.horizontal, spacing: 10) {
                for label in labels {
                    ISO.`32000`.Text(label)
                }
            }
            try ISO.`32000`.Stack._render(row, context: &context)

            #expect(context.completedPages.count == 1)
        }

        @Test
        func `Array-built and tuple-built rows end at the same position`() throws {
            func render(_ body: (inout ISO.`32000`.Context) throws -> Void) rethrows -> ISO.`32000`.Context {
                var context = ISO.`32000`.Context(
                    x: 72,
                    y: 72,
                    availableWidth: 400,
                    availableHeight: 700,
                    mediaBox: .letter,
                    fontSize: 12,
                    lineHeight: 1.0
                )
                context.advance(693)
                try body(&context)
                return context
            }

            let labels = ["Cell 1", "Cell 2", "Cell 3"]
            let array = try render { context in
                let row = ISO.`32000`.Stack(.horizontal, spacing: 10) {
                    for label in labels {
                        ISO.`32000`.Text(label)
                    }
                }
                try ISO.`32000`.Stack._render(row, context: &context)
            }
            let tuple = try render { context in
                let row = ISO.`32000`.Stack(.horizontal, spacing: 10) {
                    ISO.`32000`.Text("Cell 1")
                    ISO.`32000`.Text("Cell 2")
                    ISO.`32000`.Text("Cell 3")
                }
                try ISO.`32000`.Stack._render(row, context: &context)
            }

            #expect(array.completedPages.count == tuple.completedPages.count)
            #expect(array.layout.box.lly == tuple.layout.box.lly)
        }
    }
}
