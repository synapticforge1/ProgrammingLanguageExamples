// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.PrintStream

const val LIMIT = 1000

fun isPrime(n: Int): Boolean {
    if (n < 2) return false
    if (n % 2 == 0) return n == 2
    if (n % 3 == 0) return n == 3
    var d = 5
    while (d * d <= n) {
        if (n % d == 0) return false
        d += 2
        if (n % d == 0) return false
        d += 4
    }
    return true
}

fun eligibleDivisors(n: Int): List<Int> {
    if (n < 1) return emptyList()
    val divs = mutableListOf<Int>()
    val k = if (n % 2 != 0) 2 else 1
    var i = k + 1
    while (i * i <= n) {
        if (n % i == 0) {
            divs.add(i)
            val j = n / i
            if (j != i) divs.add(j)
        }
        i += k
    }
    if (divs.size > 1) divs.sort()
    return divs
}

fun main() {
    val out = PrintStream(System.out, false, "UTF-8")
    out.print("Calmo numbers under 1,000:\n")
    out.print("Number  Eligible divisors           Partial sums\n")
    out.print("------------------------------------------------\n")

    for (i in 2 until LIMIT) {
        val ed = eligibleDivisors(i)
        if (ed.isEmpty() || ed.size % 3 != 0) continue
        var isCalmo = true
        val ps = mutableListOf<Int>()

        for (j in ed.indices step 3) {
            val sum = ed[j] + ed[j + 1] + ed[j + 2]
            if (!isPrime(sum)) {
                isCalmo = false
                break
            }
            ps.add(sum)
        }

        if (isCalmo) {
            out.print("%3d     [%s]  \t[%s]\n".format(i, ed.joinToString(", "), ps.joinToString(", ")))
        }
    }
    out.flush()
}
