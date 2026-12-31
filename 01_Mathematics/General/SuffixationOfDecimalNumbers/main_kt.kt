// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.util.Locale
import kotlin.math.abs
import kotlin.math.floor
import kotlin.math.ln
import kotlin.math.min
import kotlin.math.pow

val suffixes = listOf("", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol")

fun suffize(input: String, digits: Int? = null, base: Int = 10): String {
    val exponentDistance = if (base == 2) 10 else 3
    val num = input.trim().replace(",", "")
    val numSign = if (num[0] == '+' || num[0] == '-') num.substring(0, 1) else ""
    var value = abs(num.toDouble())

    var suffixIndex = 0
    if (base == 10 && value >= 1e100) {
        suffixIndex = 13
        value /= 1e100
    } else if (value > 1) {
        val magnitude = floor(ln(value) / ln(base.toDouble()))
        suffixIndex = min(floor(magnitude / exponentDistance).toInt(), 12)
        value /= base.toDouble().pow(exponentDistance * suffixIndex)
    }

    val numStr = if (digits != null) {
        String.format(Locale.ROOT, "%." + digits + "f", value)
    } else {
        String.format(Locale.ROOT, "%.3f", value).trimEnd('0').trimEnd('.')
    }
    return numSign + numStr + suffixes[suffixIndex] + (if (base == 2) "i" else "")
}

fun main() {
    val tests = listOf(
        Triple("87,654,321", null, null),
        Triple("-998,877,665,544,332,211,000", 3, null),
        Triple("+112,233", 0, null),
        Triple("16,777,216", 1, null),
        Triple("456,789,100,000,000", 2, null),
        Triple("456,789,100,000,000", 2, 10),
        Triple("456,789,100,000,000", 5, 2),
        Triple("456,789,100,000.000e+00", 0, 10),
        Triple("+16777216", null, 2),
        Triple("1.2e101", null, null),
    )
    for ((num, digits, base) in tests) {
        var label = num
        if (digits != null || base != null) label += " " + (digits?.toString() ?: "None")
        if (base != null) label += " $base"
        println("$label : ${suffize(num, digits, base ?: 10)}")
    }
}
