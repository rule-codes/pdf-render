import Binary
import Byte_Primitive
import PDF_Rendering_Test_Support
import Test_Snapshot

extension Test.Snapshot.Strategy where Value == ISO.`32000`.Document, Format == [Byte] {

    static var pdf: Self {
        Test.Snapshot.Strategy<[Byte], [Byte]>(pathExtension: "pdf", diffing: .data)
            .pullback { (doc: ISO.`32000`.Document) -> [Byte] in
                do throws(ISO.`32000`.Writer.Error) {
                    return try [Byte](doc)
                } catch {
                    fatalError("PDF document could not be written: \(error)")
                }
            }
    }
}
