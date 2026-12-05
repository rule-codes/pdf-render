import PDF_Render
import Testing

enum `PDF.Rectangle Tests` {}

extension `PDF.Rectangle Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `PDF.Rectangle Tests`.Test.Unit {

    @Test
    func `init from geometry with fill`() {
        let rect = PDF.Render.Rectangle(.a4, fill: .red)
        #expect(rect.rect == .a4)
        #expect(rect.fill == .red)
        #expect(rect.stroke == nil)
    }

    @Test
    func `init from geometry with stroke`() {
        let stroke = PDF.Render.Stroke(.black, width: .quantized(2))
        let rect = PDF.Render.Rectangle(.letter, stroke: stroke)
        #expect(rect.rect == .letter)
        #expect(rect.fill == nil)
        #expect(rect.stroke == stroke)
    }

    @Test
    func `init from geometry with fill and stroke`() {
        let stroke = PDF.Render.Stroke(.blue, width: .quantized(3))
        let rect = PDF.Render.Rectangle(.a4, fill: .green, stroke: stroke)
        #expect(rect.fill == .green)
        #expect(rect.stroke == stroke)
    }

    @Test
    func `init from dimensions`() {
        let rect = PDF.Render.Rectangle(
            x: .quantized(10),
            y: .quantized(20),
            width: .quantized(100),
            height: .quantized(50),
            fill: .red
        )
        #expect(rect.rect.width == .quantized(100))
        #expect(rect.rect.height == .quantized(50))
        #expect(rect.fill == .red)
    }

    @Test
    func `init from dimensions defaults x and y to zero`() {
        let rect = PDF.Render.Rectangle(
            width: .quantized(200),
            height: .quantized(100)
        )
        #expect(rect.fill == nil)
        #expect(rect.stroke == nil)
    }

    @Test
    func `conforms to Sendable`() {
        let rect = PDF.Render.Rectangle(.a4, fill: .black)
        let _: any Sendable = rect
    }

    @Test
    func `conforms to Hashable`() {
        let rect1 = PDF.Render.Rectangle(.a4, fill: .red)
        let rect2 = PDF.Render.Rectangle(.a4, fill: .red)
        #expect(rect1 == rect2)
    }

    @Test
    func `properties are mutable`() {
        var rect = PDF.Render.Rectangle(.a4, fill: .red)
        rect.fill = .blue
        rect.stroke = PDF.Render.Stroke(.black)
        #expect(rect.fill == .blue)
        #expect(rect.stroke?.color == .black)
    }
}

extension `PDF.Rectangle Tests`.Test.Unit {

    @Test
    func `filled convenience creates rectangle with fill color`() {
        let styled = ISO.`32000`.UserSpace.Rectangle.a4.filled(.red)
        #expect(styled.fill == .red)
        #expect(styled.stroke == nil)
        #expect(styled.rect == .a4)
    }

    @Test
    func `stroked convenience creates rectangle with stroke`() {
        let styled = ISO.`32000`.UserSpace.Rectangle.letter.stroked(.black)
        #expect(styled.stroke?.color == .black)
        #expect(styled.stroke?.width == .init(1))
        #expect(styled.fill == nil)
    }

    @Test
    func `stroked convenience with custom width`() {
        let styled = ISO.`32000`.UserSpace.Rectangle.a4.stroked(.blue, width: .quantized(5))
        #expect(styled.stroke?.color == .blue)
        #expect(styled.stroke?.width == .init(5))
    }

    @Test
    func `styled convenience with both fill and stroke`() {
        let stroke = PDF.Render.Stroke(.black, width: .quantized(2))
        let styled = ISO.`32000`.UserSpace.Rectangle.a4.styled(fill: .red, stroke: stroke)
        #expect(styled.fill == .red)
        #expect(styled.stroke == stroke)
    }

    @Test
    func `styled convenience with nil values`() {
        let styled = ISO.`32000`.UserSpace.Rectangle.a4.styled()
        #expect(styled.fill == nil)
        #expect(styled.stroke == nil)
    }
}

extension `PDF.Rectangle Tests`.Test.`Edge Case` {

    @Test
    func `rectangles with different fills are not equal`() {
        let rect1 = PDF.Render.Rectangle(.a4, fill: .red)
        let rect2 = PDF.Render.Rectangle(.a4, fill: .blue)
        #expect(rect1 != rect2)
    }

    @Test
    func `rectangles with different strokes are not equal`() {
        let rect1 = PDF.Render.Rectangle(.a4, stroke: PDF.Render.Stroke(.black, width: .quantized(1)))
        let rect2 = PDF.Render.Rectangle(.a4, stroke: PDF.Render.Stroke(.black, width: .quantized(2)))
        #expect(rect1 != rect2)
    }

    @Test
    func `rectangle with no fill and no stroke`() {
        let rect = PDF.Render.Rectangle(.a4)
        #expect(rect.fill == nil)
        #expect(rect.stroke == nil)
    }
}
