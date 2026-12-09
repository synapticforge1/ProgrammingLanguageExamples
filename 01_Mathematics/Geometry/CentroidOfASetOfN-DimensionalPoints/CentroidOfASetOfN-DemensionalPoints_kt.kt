fun centroid(pts: Array<DoubleArray>) {
    val n = pts.size
    val d = pts[0].size
    val ctr = DoubleArray(d) { 0.0 }
    for (j in 0 until d) {
        for (i in 0 until n) {
            ctr[j] += pts[i][j]
        }
        ctr[j] /= n
    }
    println(pts.joinToString(prefix = "{", postfix = "} => Centroid: {") { point ->
        point.joinToString(prefix = "{", postfix = "}", transform = Double::toString)
    } + ctr.joinToString(prefix = "", postfix = "}", transform = Double::toString))
}

fun main() {
    val pts1 = arrayOf(doubleArrayOf(1.0), doubleArrayOf(2.0), doubleArrayOf(3.0))
    val pts2 = arrayOf(doubleArrayOf(8.0, 2.0), doubleArrayOf(0.0, 0.0))
    val pts3 = arrayOf(doubleArrayOf(5.0, 5.0, 0.0), doubleArrayOf(10.0, 10.0, 0.0))
    val pts4 = arrayOf(doubleArrayOf(1.0, 3.1, 6.5), doubleArrayOf(-2.0, -5.0, 3.4), doubleArrayOf(-7.0, -4.0, 9.0), doubleArrayOf(2.0, 0.0, 3.0))
    val pts5 = arrayOf(doubleArrayOf(0.0, 0.0, 0.0, 0.0, 1.0), doubleArrayOf(0.0, 0.0, 0.0, 1.0, 0.0), doubleArrayOf(0.0, 0.0, 1.0, 0.0, 0.0), doubleArrayOf(0.0, 1.0, 0.0, 0.0, 0.0))
    centroid(pts1)
    centroid(pts2)
    centroid(pts3)
    centroid(pts4)
    centroid(pts5)
}