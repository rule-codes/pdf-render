#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_32000
    import PDF
    import PDF_Render
    import Renderer
    import Renderer_Document
    import Testing

    extension Allocations {
        @Test
        func `PDF Render init makes its state and its graphics stack`() {
            let configuration = PDF.Render.Configuration()
            Self.record("PDF.Render.init(_:)", expected: 2) {
                Benchmark.consume(PDF.Render(configuration))
            }
        }

        @Test
        func `PDF Render marker of no list makes no allocation`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.marker()", expected: 0) {
                Benchmark.consume(render.marker())
            }
        }

        @Test
        func `PDF Render push list grows the list stack`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.push(list:)", expected: 1) {
                Benchmark.consume(render.push(list: .unordered))
            }
        }

        @Test
        func `PDF Render measure copies the state it restores`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.measure(_:)", expected: 1) {
                Benchmark.consume(((try? render.measure({ _ in })) as ISO.`32000`.UserSpace.Height?))
            }
        }

        @Test
        func `PDF Render text builds a run and keeps it`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.text(_:)", expected: 3) {
                Benchmark.consume(try? render.text("a"))
            }
        }

        @Test
        func `PDF Render image writes its alternative text into the page`() {
            var render = PDF.Render(PDF.Render.Configuration())
            Self.record("PDF.Render.image(source:alt:)", expected: 21) {
                Benchmark.consume(try? render.image(source: "a", alt: "a"))
            }
        }

        @Test
        func `PDF Render View render writes a divider into the content stream`() {
            var render = PDF.Render(PDF.Render.Configuration())
            let divider = PDF.Render.Divider()
            Self.record("PDF.Render.View.render(context:)", expected: 1) {
                Benchmark.consume(try? divider.render(context: &render))
            }
        }

        @Test
        func `ISO 32000 Document init renders a divider into a document`() {
            let divider = PDF.Render.Divider()
            Self.record("ISO.`32000`.Document.init(configuration:_:)", expected: 7) {
                Benchmark.consume(((try? ISO.`32000`.Document({ divider })) as ISO.`32000`.Document?))
            }
        }
    }
#endif
