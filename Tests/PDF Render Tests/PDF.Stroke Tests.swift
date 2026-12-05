import PDF_Render
import Testing

enum `PDF.Stroke Tests` {}

extension `PDF.Stroke Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `PDF.Stroke Tests`.Test.Unit {

    @Test
    func `init with color defaults width to 1`() {
        let stroke = PDF.Render.Stroke(.black)
        #expect(stroke.color == .black)
        #expect(stroke.width == .quantized(1))
    }

    @Test
    func `init with color and custom width`() {
        let stroke = PDF.Render.Stroke(.red, width: .quantized(3))
        #expect(stroke.color == .red)
        #expect(stroke.width == .quantized(3))
    }

    @Test
    func `conforms to Sendable`() {
        let stroke = PDF.Render.Stroke(.black)
        let _: any Sendable = stroke
    }

    @Test
    func `conforms to Hashable`() {
        let stroke1 = PDF.Render.Stroke(.black, width: .quantized(2))
        let stroke2 = PDF.Render.Stroke(.black, width: .quantized(2))
        #expect(stroke1 == stroke2)
    }

    @Test
    func `properties are mutable`() {
        var stroke = PDF.Render.Stroke(.black)
        stroke.color = .red
        stroke.width = .quantized(5)
        #expect(stroke.color == .red)
        #expect(stroke.width == .quantized(5))
    }

    @Test
    func `different colors produce different strokes`() {
        let black = PDF.Render.Stroke(.black)
        let red = PDF.Render.Stroke(.red)
        #expect(black != red)
    }

    @Test
    func `different widths produce different strokes`() {
        let thin = PDF.Render.Stroke(.black, width: .quantized(1))
        let thick = PDF.Render.Stroke(.black, width: .quantized(5))
        #expect(thin != thick)
    }

    @Test
    func `RGB color stroke`() {
        let stroke = PDF.Render.Stroke(.rgb(r: 0.5, g: 0.3, b: 0.7))
        #expect(stroke.color == .rgb(r: 0.5, g: 0.3, b: 0.7))
    }

    @Test
    func `gray color stroke`() {
        let stroke = PDF.Render.Stroke(.gray(0.5))
        #expect(stroke.color == .gray(0.5))
    }
}

extension `PDF.Stroke Tests`.Test.`Edge Case` {

    @Test
    func `stroke with all named colors`() {
        let colors: [ISO.`32000`.Color] = [.black, .white, .red, .green, .blue]
        for color in colors {
            let stroke = PDF.Render.Stroke(color)
            #expect(stroke.color == color)
        }
    }
}
