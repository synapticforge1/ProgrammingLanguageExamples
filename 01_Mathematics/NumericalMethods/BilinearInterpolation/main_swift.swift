// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
import Foundation

struct Image {
    let width: Int, height: Int
    var pixels: [[Int]]

    init(width: Int, height: Int) {
        self.width = width
        self.height = height
        pixels = Array(repeating: [0, 0, 0], count: width * height)
    }

    /// A plain-text PPM: P3, width, height, 255, then r g b per pixel.
    init(contentsOfFile path: String) throws {
        let text = try String(contentsOfFile: path, encoding: .utf8)
        let values = text.split(whereSeparator: \.isWhitespace).dropFirst().map { Int($0)! }
        self.init(width: values[0], height: values[1])
        for i in pixels.indices {
            pixels[i] = Array(values[(3 + i * 3)..<(6 + i * 3)])
        }
    }

    func getPixel(_ x: Int, _ y: Int) -> [Int] { pixels[y * width + x] }
    mutating func putPixel(_ x: Int, _ y: Int, _ rgb: [Int]) { pixels[y * width + x] = rgb }

    func save(toFile path: String) throws {
        var out = "P3\n\(width) \(height)\n255\n"
        for y in 0..<height {
            let row = pixels[(y * width)..<((y + 1) * width)]
            out += row.joined().map(String.init).joined(separator: " ") + "\n"
        }
        try out.write(toFile: path, atomically: false, encoding: .utf8)
    }

    func checksum() -> Int {
        pixels.joined().reduce(0) { ($0 * 31 + $1) % 1000003 }
    }
}

func lerp(_ s: Double, _ e: Double, _ t: Double) -> Double {
    s + (e - s) * t
}

func blerp(_ c00: Int, _ c10: Int, _ c01: Int, _ c11: Int, _ tx: Double, _ ty: Double) -> Double {
    lerp(lerp(Double(c00), Double(c10), tx), lerp(Double(c01), Double(c11), tx), ty)
}

func scale(_ image: Image, _ scaleX: Double, _ scaleY: Double) -> Image {
    let width = image.width, height = image.height
    let newWidth = Int(Double(width) * scaleX)
    let newHeight = Int(Double(height) * scaleY)
    var newImage = Image(width: newWidth, height: newHeight)

    for x in 0..<newWidth {
        for y in 0..<newHeight {
            let gx = Double(x) / Double(newWidth) * Double(width - 1)
            let gy = Double(y) / Double(newHeight) * Double(height - 1)
            let gxi = Int(gx)
            let gyi = Int(gy)

            let c00 = image.getPixel(gxi, gyi)
            let c10 = image.getPixel(min(gxi + 1, width - 1), gyi)
            let c01 = image.getPixel(gxi, min(gyi + 1, height - 1))
            let c11 = image.getPixel(min(gxi + 1, width - 1), min(gyi + 1, height - 1))

            var rgb = [0, 0, 0]
            for i in 0..<3 {
                rgb[i] = Int(blerp(c00[i], c10[i], c01[i], c11[i], gx - Double(gxi), gy - Double(gyi)))
            }
            newImage.putPixel(x, y, rgb)
        }
    }
    return newImage
}

let image = try Image(contentsOfFile: "rsc/test_image.ppm")
let image2 = scale(image, 1.6, 1.6)
try image2.save(toFile: "test_image_larger.ppm")
print("Wrote test_image_larger.ppm: \(image2.width)x\(image2.height), checksum \(image2.checksum())")
