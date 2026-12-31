// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

// 14 significant digits (D74), an exact tie going to the even digit, in the form of Python's repr
fun fmt(x: Double): String {
    val b = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN))
    var d = b.unscaledValue().abs().toString()
    val e = d.length - 1 - b.scale()
    d = d.trimEnd('0')
    if (d.isEmpty()) d = "0"
    val sign = if (x < 0) "-" else ""
    if (e < -4 || e >= 16) {
        val m = if (d.length > 1) d[0] + "." + d.substring(1) else d
        return sign + m + "e" + (if (e < 0) "-" else "+") + (if (Math.abs(e) < 10) "0" else "") + Math.abs(e)
    }
    if (e < 0) return sign + "0." + "0".repeat(-e - 1) + d
    if (d.length <= e + 1) return sign + d + "0".repeat(e + 1 - d.length) + ".0"
    return sign + d.substring(0, e + 1) + "." + d.substring(e + 1)
}

fun main() {
    var oldPhi = 1.0
    var phi = 1.0
    var iters = 0
    val limit = 1e-5
    while (true) {
        phi = 1.0 + 1.0 / oldPhi
        iters++
        if (Math.abs(phi - oldPhi) <= limit) break
        oldPhi = phi
    }
    println("Final value of phi : ${fmt(phi)}")
    val actualPhi = (1.0 + Math.sqrt(5.0)) / 2.0
    println("Number of iterations : $iters")
    println("Error (approx) : ${fmt(phi - actualPhi)}")
}
