public import Byte
public import Geometry
public import ISO_32000

extension ISO.`32000`.Context.List {

    public enum Marker: Sendable {

        case text(bytes: [Byte], font: ISO.`32000`.Font)

        case strokedCircle(
            ISO.`32000`.UserSpace.Circle,
            strokeWidth: ISO.`32000`.UserSpace.Width
        )

        case filledCircle(ISO.`32000`.UserSpace.Circle)

        case filledSquare(ISO.`32000`.UserSpace.Rectangle)
    }
}
