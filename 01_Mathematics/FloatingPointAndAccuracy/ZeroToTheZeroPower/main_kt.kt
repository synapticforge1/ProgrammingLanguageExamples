// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses Double.pow; a Decimal base throws on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
import kotlin.math.pow
import java.util.Locale

fun decimalPow(base: Double, exponent: Int): String {
    if (base == 0.0 && exponent == 0) throw ArithmeticException("InvalidOperation")
    return "0"
}

fun main() {
    val label = listOf("0", "0.0", "0", "0", "-0.0", "-0.0")
    val decimal = listOf(false, false, true, false, false, true)
    val value = listOf(0.0, 0.0, 0.0, 0.0, -0.0, -0.0)
    val out = StringBuilder()
    for (i in 0 until 6) {
        for (j in 0 until 6) {
            val ans = try {
                if (!decimal[i]) String.format(Locale.ROOT, "%.1f", value[i].pow(value[j]))
                else decimalPow(value[i], value[j].toInt())
            } catch (e: ArithmeticException) {
                "<Exception raised>"
            }
            out.append(String.format("%5s ** %-5s =   %s\n", label[i], label[j], ans))
        }
    }
    print(out)
}
