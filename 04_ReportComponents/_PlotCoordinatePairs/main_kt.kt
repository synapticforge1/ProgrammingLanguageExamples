// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated to write an SVG file instead of showing a JFreeChart window (D16). See ATTRIBUTION.md.
import java.io.File

fun main() {
    val x = intArrayOf(0, 1, 2, 3, 4, 5, 6, 7, 8, 9)
    // y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
    val y = intArrayOf(27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800)
    val px = x.map { 40 + 36 * it }
    val py = y.map { 260 - (it * 12 + 50) / 100 }
    val sb = StringBuilder()
    sb.append("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n")
    sb.append("<rect width=\"400\" height=\"300\" fill=\"white\"/>\n")
    sb.append("<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n")
    sb.append("<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n")
    for (xi in x) sb.append("<text x=\"${40 + 36 * xi}\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">$xi</text>\n")
    for (v in 0..200 step 50) sb.append("<text x=\"34\" y=\"${260 - v * 12 / 10 + 4}\" font-size=\"11\" text-anchor=\"end\">$v</text>\n")
    sb.append("<polyline fill=\"none\" stroke=\"blue\" points=\"")
    sb.append(px.indices.joinToString(" ") { "${px[it]},${py[it]}" })
    sb.append("\"/>\n")
    for (i in px.indices) sb.append("<circle cx=\"${px[i]}\" cy=\"${py[i]}\" r=\"3\" fill=\"red\"/>\n")
    sb.append("</svg>\n")
    File("plot.svg").writeText(sb.toString())
    println("Wrote plot.svg with ${x.size} points")
}
