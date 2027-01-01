// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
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

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
class Fitting {
    private val parts = 4
    private val partDigits = 15
    private val maxDigits = parts * partDigits
    private val partLimit = power(10, partDigits)
    private val unit = LongArray(partDigits) { power(10, partDigits - 1 - it) } // what one of each digit in a part is worth

    private val power = Array(10) { LongArray(parts) }
    // One row for each digit, made once, so that the search creates no objects.
    private val totals = Array(10) { LongArray(parts) }
    private val tops = Array(10) { LongArray(parts) }
    private val seenBefore = Array(11) { IntArray(10) }
    private val count = IntArray(10)
    private val found = mutableListOf<String>() // with zeros in front, so that sorting texts sorts numbers
    private var length = 0

    // Sets result to sum + times * power.
    private fun add(sum: LongArray, power: LongArray, times: Int, result: LongArray) {
        var carry = 0L
        for (i in parts - 1 downTo 0) {
            val value = sum[i] + power[i] * times + carry
            carry = value / partLimit
            result[i] = value - carry * partLimit
        }
    }

    private fun digitAt(sum: LongArray, place: Int) = (sum[place / partDigits] / unit[place % partDigits] % 10).toInt()

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    // The sum so far is in totals[digit].
    private fun fill(digit: Int, places: Int, alreadyFixed: Int, alreadySmall: Int) {
        val total = totals[digit]
        val top = tops[digit]
        add(total, power[digit], places, top)
        val seen = seenBefore[digit + 1].copyInto(seenBefore[digit])
        val first = maxDigits - length // the place of the first digit; those before it must stay 0
        var fixed = alreadyFixed
        var small = alreadySmall
        while (fixed < maxDigits) {
            val d = digitAt(total, fixed)
            if (d != digitAt(top, fixed)) break
            if (fixed < first) {
                if (d != 0) return
            } else {
                if (d == 0 && fixed == first && length > 1) return
                seen[d]++
                if (if (d > digit) seen[d] > count[d] else ++small > places) return
            }
            fixed++
        }
        if (fixed == maxDigits) { // the limits are equal, and every digit fits
            found += total.joinToString("") { it.toString().padStart(partDigits, '0') }
            return
        }
        small -= seen[digit]
        for (times in seen[digit]..places - small) {
            count[digit] = times
            add(total, power[digit], times, totals[digit - 1])
            fill(digit - 1, places - times, fixed, small)
        }
    }

    fun search(maxLen: Int): List<String> {
        val zero = LongArray(parts)
        for (p in power) p[parts - 1] = 1
        for (len in 1..maxLen) {
            length = len
            for (d in 0..9) add(zero, power[d], d, power[d])
            fill(9, length, 0, 0)
        }
        return found.sorted().map { it.dropLast(1).trimStart('0') + it.last() }
    }
}

fun report(name: String, maxLen: Int, search: (Int) -> List<Any>) {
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
    report("Combinations that still fit", 15) { Fitting().search(it) }
    report("Combinations that still fit", 60) { Fitting().search(it) }
}
