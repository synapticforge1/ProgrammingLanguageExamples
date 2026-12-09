import java.awt.Color
import java.awt.image.BufferedImage
import javax.imageio.ImageIO
import java.io.File

fun lerp(s: Float, e: Float, t: Float): Float {
    return s + (e - s) * t
}

fun blerp(c00: Color, c10: Color, c01: Color, c11: Color, tx: Float, ty: Float): Color {
    val red = lerp(lerp(c00.red.toFloat(), c10.red.toFloat(), tx), lerp(c01.red.toFloat(), c11.red.toFloat(), tx), ty).toInt()
    val green = lerp(lerp(c00.green.toFloat(), c10.green.toFloat(), tx), lerp(c01.green.toFloat(), c11.green.toFloat(), tx), ty).toInt()
    val blue = lerp(lerp(c00.blue.toFloat(), c10.blue.toFloat(), tx), lerp(c01.blue.toFloat(), c11.blue.toFloat(), tx), ty).toInt()
    return Color(red, green, blue)
}

fun scale(self: BufferedImage, scaleX: Float, scaleY: Float): BufferedImage {
    val newWidth = (self.width * scaleX).toInt()
    val newHeight = (self.height * scaleY).toInt()
    val newImage = BufferedImage(newWidth, newHeight, self.type)
    for (x in 0 until newWidth) {
        for (y in 0 until newHeight) {
            val gx = x.toFloat() / newWidth * (self.width - 1)
            val gy = y.toFloat() / newHeight * (self.height - 1)
            val gxi = gx.toInt()
            val gyi = gy.toInt()
            val c00 = Color(self.getRGB(gxi, gyi))
            val c10 = Color(self.getRGB(gxi + 1, gyi))
            val c01 = Color(self.getRGB(gxi, gyi + 1))
            val c11 = Color(self.getRGB(gxi + 1, gyi + 1))
            val rgb = blerp(c00, c10, c01, c11, gx - gxi, gy - gyi)
            newImage.setRGB(x, y, rgb.rgb)
        }
    }
    return newImage
}

fun main() {
    val originalImage = ImageIO.read(File("Lenna100.jpg"))
    val result = scale(originalImage, 1.6f, 1.6f)
    ImageIO.write(result, "jpg", File("Lenna100_larger.jpg"))
}