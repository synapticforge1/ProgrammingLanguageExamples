// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
import java.util.Locale

// Kotlin's pow works with doubles, so this multiplies integers.
fun power(base: Long, exponent: Int): Long {
    var result = 1L
    repeat(exponent) { result *= base }
    return result
}

fun digitPowers(length: Int) = LongArray(10) { power(it.toLong(), length) }

// Tests every number; takes the digits off with division and looks their powers up in a table.
fun byDivision(maxLen: Int): List<Long> {
    val found = mutableListOf<Long>()
    for (length in 1..maxLen) {
        val power = digitPowers(length)
        val end = power(10, length)
        for (n in (if (length == 1) 0 else end / 10)..<end) {
            var rest = n
            var total = 0L
            while (rest > 0) {
                total += power[(rest % 10).toInt()]
                rest /= 10
            }
            if (total == n) found += n
        }
    }
    return found
}

// Tests every number; reads the digits from its text and computes each power again.
fun byText(maxLen: Int): List<Long> {
    val found = mutableListOf<Long>()
    for (n in 0..<power(10, maxLen)) {
        val text = n.toString()
        var total = 0L
        for (c in text) total += power((c - '0').toLong(), text.length)
        if (total == n) found += n
    }
    return found
}

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, this picks how often each digit occurs, and keeps the ten counts in one Long, 4 bits per digit. A table
// gives the counts of three digits at a time, so the check is five additions and one comparison, without a branch per digit.
class Combinations {
    private val maxLength = 15 // the largest count that fits in 4 bits
    private val countsOf = LongArray(1000) { one(it / 100) + one(it / 10 % 10) + one(it % 10) }
    private val found = mutableListOf<Long>()
    private var power = LongArray(10)
    private var low = 0L // the sums with the right number of digits: low <= total < high
    private var high = 0L

    // The digit `d`, counted once.
    private fun one(d: Int) = 1L shl (4 * d)

    private fun check(total: Long, counts: Long) {
        if (total < low || total >= high) return
        var seen = 0L
        var rest = total
        repeat(maxLength / 3) {
            seen += countsOf[(rest % 1000).toInt()]
            rest /= 1000
        }
        if (seen == counts) found += total
    }

    // Fills `places` more places with the digits from `digit` down to 0.
    private fun extend(digit: Int, places: Int, total: Long, counts: Long) {
        if (digit == 0) {
            check(total, counts + places) // zeros add nothing to the sum
            return
        }
        for (times in 0..places) extend(digit - 1, places - times, total + times * power[digit], counts + times * one(digit))
    }

    fun search(maxLen: Int): List<Long> {
        for (length in 1..maxLen) {
            power = digitPowers(length)
            high = power(10, length)
            low = if (length == 1) 0 else high / 10
            // The check always reads 15 digits, so count the leading zeros too.
            extend(9, length, 0, (maxLength - length).toLong())
        }
        return found.sorted()
    }
}

fun report(name: String, maxLen: Int, search: (Int) -> List<Long>) {
    val start = System.nanoTime()
    val found = search(maxLen)
    val ms = (System.nanoTime() - start) / 1e6
    println("$name, up to $maxLen digits: ${found.size} found")
    println(found.joinToString(" "))
    System.err.println("%s, up to %d digits: %.3f ms".format(Locale.ROOT, name, maxLen, ms))
}

fun main() {
    report("Every number, by division", 6, ::byDivision)
    report("Every number, by text", 6, ::byText)
    report("Each combination of digits", 6) { Combinations().search(it) }
    report("Each combination of digits", 15) { Combinations().search(it) }
}
