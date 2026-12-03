import Layout
import PDF_Rendering_Test_Support
import Test_Snapshot
import Testing
import Tests_Inline_Snapshot

@Suite
struct PDFTableSnapshotTests {
}

extension PDFTableSnapshotTests {
    @Suite struct Snapshot {}
}

extension PDFTableSnapshotTests.Snapshot {
    @Test
    func `table rendering`() throws {
        let cellWidth: ISO.`32000`.UserSpace.Width = 80
        let rowHeight: ISO.`32000`.UserSpace.Height = 20
        let headerBg: ISO.`32000`.Color = .rgb(r: 0.2, g: 0.4, b: 0.6)
        let altRowBg: ISO.`32000`.Color = .gray(0.95)
        let footerBg: ISO.`32000`.Color = .gray(0.85)
        let borderStroke: ISO.`32000`.Stroke = .init(.gray(0.4))

        let headers = ["Region", "Q1", "Q2", "Q3", "Q4", "Total"]
        let dataRows: [(values: [String], alt: Bool)] = [
            (["North", "1,200", "1,350", "1,100", "1,450", "5,100"], false),
            (["South", "980", "1,100", "1,250", "1,180", "4,510"], true),
            (["East", "1,500", "1,420", "1,380", "1,600", "5,900"], false),
            (["West", "1,100", "1,200", "1,150", "1,300", "4,750"], true),
        ]
        let footerValues = ["Total", "4,780", "5,070", "4,880", "5,530", "20,260"]

        let document = try ISO.`32000`.Document(
            configuration: .init(
                version: .v2_0,
                info: .init(
                    title: "Table Test",
                    author: "swift-pdf-rendering"
                )
            )
        ) {
            ISO.`32000`.Stack(.vertical, spacing: 16) {
                ISO.`32000`.Text("ISO 32000-2:2020 Table Structure Types", state: .init(fontSize: 18))
                ISO.`32000`.Spacer(8)

                ISO.`32000`.Table(summary: "Regional sales summary") {
                    ISO.`32000`.Table.Header()(headers) { header in
                        ISO.`32000`.Table.Header.Cell(scope: .column)(
                            width: cellWidth,
                            height: rowHeight,
                            fill: headerBg,
                            stroke: borderStroke
                        ) {
                            ISO.`32000`.Text(header, state: .init(fontSize: 10))
                        }
                    }

                    ISO.`32000`.Table.Body()(dataRows) { row in
                        ISO.`32000`.Table.Row()(row.values) { value in
                            ISO.`32000`.Table.Row.Cell()(
                                width: cellWidth,
                                height: rowHeight,
                                fill: row.alt ? altRowBg : nil,
                                stroke: borderStroke
                            ) {
                                ISO.`32000`.Text(value, state: .init(fontSize: 9))
                            }
                        }
                    }

                    ISO.`32000`.TFoot()(footerValues) { value in
                        ISO.`32000`.Table.Row.Cell()(
                            width: cellWidth,
                            height: rowHeight,
                            fill: footerBg,
                            stroke: borderStroke
                        ) {
                            ISO.`32000`.Text(value, state: .init(fontSize: 10))
                        }
                    }
                }

                ISO.`32000`.Spacer(20)
                ISO.`32000`.Text("Table: Regional Sales Summary (in thousands)", state: .init(fontSize: 10))
            }
        }

        snapshot(as: .pdf, named: "table-rendering") { document }
    }
}
