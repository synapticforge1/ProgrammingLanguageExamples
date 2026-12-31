// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
import java.io.File
import java.awt.image.BufferedImage

/* gets the 'n'th byte of a 4-byte integer */
operator fun Int.get(n: Int) = (this shr (n * 8)) and 0xFF 

fun lerp(s: Float, e: Float, t: Float) = s + (e - s) * t

fun blerp(c00: Float, c10: Float, c01: Float, c11: Float, tx: Float, ty: Float) =
    lerp(lerp(c00, c10, tx), lerp(c01,c11, tx), ty)

fun BufferedImage.scale(scaleX: Float, scaleY: Float): BufferedImage {
    val newWidth  = (width * scaleX).toInt()
    val newHeight = (height * scaleY).toInt()
    val newImage  = BufferedImage(newWidth, newHeight, type)
    for (x in 0 until newWidth) {
        for (y in 0 until newHeight) {
            val gx = x.toFloat() / newWidth * (width - 1)
            val gy = y.toFloat() / newHeight * (height - 1)
            val gxi = gx.toInt()
            val gyi = gy.toInt()
            var rgb = 0
            val c00 = getRGB(gxi, gyi)
            val c10 = getRGB(gxi + 1, gyi)
            val c01 = getRGB(gxi, gyi + 1)
            val c11 = getRGB(gxi + 1, gyi + 1)
            for (i in 0..2) {
                val b00 = c00[i].toFloat()
                val b10 = c10[i].toFloat()
                val b01 = c01[i].toFloat()
                val b11 = c11[i].toFloat()
                val ble = blerp(b00, b10, b01, b11, gx - gxi, gy - gyi).toInt() shl (8 * i)
                rgb = rgb or ble
            }
            newImage.setRGB(x, y, rgb)
        }
    }
    return newImage
}

/* a plain-text PPM: P3, width, height, 255, then r g b per pixel (ImageIO does not read this format) */
fun readPpm(file: File): BufferedImage {
    val v = file.readText().trim().split(Regex("\\s+")).drop(1).map { it.toInt() }
    val image = BufferedImage(v[0], v[1], BufferedImage.TYPE_INT_RGB)
    for (y in 0 until image.height) {
        for (x in 0 until image.width) {
            val p = 3 + (y * image.width + x) * 3
            image.setRGB(x, y, (v[p] shl 16) or (v[p + 1] shl 8) or v[p + 2])
        }
    }
    return image
}

/* red, green and blue of every pixel, one list per row */
fun BufferedImage.rows() =
    (0 until height).map { y -> (0 until width).flatMap { x -> getRGB(x, y).let { listOf(it[2], it[1], it[0]) } } }

fun main() {
    val image = readPpm(File("rsc/test_image.ppm"))
    val image2 = image.scale(1.6f, 1.6f)
    val rows = image2.rows()
    File("test_image_larger.ppm").writeText(
        "P3\n${image2.width} ${image2.height}\n255\n" + rows.joinToString("") { it.joinToString(" ") + "\n" })
    val checksum = rows.flatten().fold(0) { total, v -> (total * 31 + v) % 1000003 }
    println("Wrote test_image_larger.ppm: ${image2.width}x${image2.height}, checksum $checksum")
}
