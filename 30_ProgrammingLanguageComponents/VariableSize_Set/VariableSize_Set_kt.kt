import kotlin.math.*

fun main() {
    val i: Int = 5
    val r: Char = '5'
    val f: Double = 5.0
    val c: Complex = Complex(0.0, 5.0)
    println("i: ${Int.SIZE_BYTES} bytes")
    println("r: ${Char.SIZE_BYTES} bytes")
    println("f: ${Double.SIZE_BYTES} bytes")
    println("c: ${Complex.SIZE_BYTES} bytes") // Assuming a custom Complex class with a static SIZE_BYTES property
    val iMin: Byte = 5
    val rMin: Char = '5'
    val fMin: Float = 5.0f
    val cMin: Complex = Complex(0.0, 5.0)
    println("iMin: ${Byte.SIZE_BYTES} bytes")
    println("rMin: ${Char.SIZE_BYTES} bytes")
    println("fMin: ${Float.SIZE_BYTES} bytes")
    println("cMin: ${Complex.SIZE_BYTES} bytes") // Assuming a custom Complex class with a static SIZE_BYTES property
}

data class Complex(val real: Double, val imaginary: Double) {
    companion object {
        val SIZE_BYTES = Double.SIZE_BYTES * 2 // Assuming each part of the complex number is a Double
    }
}


