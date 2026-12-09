import kotlin.math.PI
import kotlin.math.round

object Angles {

    fun print(vararg angles: Double) {
        val names = arrayOf("Degrees", "Gradians", "Mils", "Radians")
        val rnd: (Double) -> Double = { a -> round(a * 10000) / 10000 }
        val normal = arrayOf(::normalizeDeg, ::normalizeGrad, ::normalizeMil, ::normalizeRad)
        val convert: Array<Array<(Double) -> Double>> = arrayOf(
            arrayOf({ a -> a }, ::degToGrad, ::degToMil, ::degToRad),
            arrayOf(::gradToDeg, { a -> a }, ::gradToMil, ::gradToRad),
            arrayOf(::milToDeg, ::milToGrad, { a -> a }, ::milToRad),
            arrayOf(::radToDeg, ::radToGrad, ::radToMil, { a -> a })
        )
        println("Angle".padEnd(16) + "Normalized".padEnd(16) + "Unit".padEnd(16) +
                "Degrees".padEnd(16) + "Gradians".padEnd(16) + "Mils".padEnd(16) + "Radians".padEnd(16))
        for (angle in angles) {
            for (i in 0..3) {
                val nAngle = normal[i](angle)
                println(rnd(angle).toString().padEnd(16) +
                        rnd(nAngle).toString().padEnd(16) +
                        names[i].padEnd(16) +
                        rnd(convert[i][0](nAngle)).toString().padEnd(16) +
                        rnd(convert[i][1](nAngle)).toString().padEnd(16) +
                        rnd(convert[i][2](nAngle)).toString().padEnd(16) +
                        rnd(convert[i][3](nAngle)).toString().padEnd(16))
            }
        }
    }

    fun normalizeDeg(angle: Double) = normalize(angle, 360.0)
    fun normalizeGrad(angle: Double) = normalize(angle, 400.0)
    fun normalizeMil(angle: Double) = normalize(angle, 6400.0)
    fun normalizeRad(angle: Double) = normalize(angle, 2 * PI)
    private fun normalize(angle: Double, N: Double): Double {
        var a = angle
        while (a <= -N) a += N
        while (a >= N) a -= N
        return a
    }

    fun degToGrad(angle: Double) = angle * 10 / 9
    fun degToMil(angle: Double) = angle * 160 / 9
    fun degToRad(angle: Double) = angle * PI / 180
    fun gradToDeg(angle: Double) = angle * 9 / 10
    fun gradToMil(angle: Double) = angle * 16
    fun gradToRad(angle: Double) = angle * PI / 200
    fun milToDeg(angle: Double) = angle * 9 / 160
    fun milToGrad(angle: Double) = angle / 16
    fun milToRad(angle: Double) = angle * PI / 3200
    fun radToDeg(angle: Double) = angle * 180 / PI
    fun radToGrad(angle: Double) = angle * 200 / PI
    fun radToMil(angle: Double) = angle * 3200 / PI
}

fun main(){
        println(-2.0, -1.0, 0.0, 1.0, 2.0, 6.2831853, 16.0, 57.2957795, 359.0, 6399.0, 1_000_000.0)
}