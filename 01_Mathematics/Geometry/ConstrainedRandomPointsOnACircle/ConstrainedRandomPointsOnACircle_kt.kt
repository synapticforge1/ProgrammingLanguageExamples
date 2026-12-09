import java.awt.Color
import java.awt.Graphics
import java.awt.image.BufferedImage
import java.io.File
import javax.imageio.ImageIO
import kotlin.math.sqrt
import kotlin.random.Random

fun main() {
    val points = mutableListOf<Pair<Int, Int>>()
    for (y in -15..15) {
        for (x in -15..15) {
            val c = sqrt((x * x + y * y).toDouble())
            if (c in 10.0..15.0) {
                points.add(Pair(x, y))
            }
        }
    }

    val bm = BufferedImage(600, 600, BufferedImage.TYPE_INT_ARGB)
    val g: Graphics = bm.createGraphics()
    g.color = Color.MAGENTA

    for (count in 0 until 100) {
        val (x, y) = points[Random.nextInt(points.size)]
        g.fillOval(290 + 19 * x, 290 + 19 * y, 10, 10)
    }

    val filename = "Constrained Random Circle_kt.png"
    ImageIO.write(bm, "png", File(filename))

    // Note: In Kotlin, there's no direct equivalent to Process.Start from C#.
    // You would typically use Desktop.getDesktop().open(File(filename)) on a desktop application.
    // However, this is platform dependent and may not work on all systems/environments.
}