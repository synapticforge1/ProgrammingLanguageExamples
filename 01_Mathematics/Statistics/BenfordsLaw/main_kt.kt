// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.math.BigInteger
import java.util.Locale

interface NumberGenerator {
    val numbers: Array<BigInteger>
}

class Benford(ng: NumberGenerator) {
    override fun toString() = str

    private val firstDigits = IntArray(9)
    private val count = ng.numbers.size.toDouble()
    private val str: String

    init {
        for (n in ng.numbers) {
            firstDigits[n.toString().substring(0, 1).toInt() - 1]++
        }

        str = with(StringBuilder()) {
            append("%-12s%-12s%-12s\n".format("digit", "actual", "expected"))
            for (i in firstDigits.indices) {
                append("%-12d%-12.6f%-12.6f\n".format(Locale.ROOT, i + 1, firstDigits[i] / count, Math.log10(1 + 1.0 / (i + 1))))
            }

            toString()
        }
    }
}

object FibonacciGenerator : NumberGenerator {
    override val numbers: Array<BigInteger> by lazy {
        val fib = Array<BigInteger>(1000, { BigInteger.ONE })
        for (i in 2 until fib.size)
            fib[i] = fib[i - 2].add(fib[i - 1])
        fib
    }
}

fun main() = print(Benford(FibonacciGenerator))
