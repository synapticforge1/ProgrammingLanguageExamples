// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
import java.math.BigInteger
import java.util.Locale

const val BILLION = 1_000_000_000L

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
fun oneDigitAtATime(n: Int): String {
    val passes = n + 10
    val rest = IntArray(passes * 10 / 3 + 10) { 2 }
    val digits = CharArray(passes)
    for (done in 0..<passes) {
        var carry = 0
        for (i in rest.lastIndex downTo 1) {
            val number = rest[i] * 10 + carry
            val whole = number / (2 * i + 1)
            rest[i] = number - whole * (2 * i + 1)
            carry = whole * i
        }
        val number = rest[0] * 10 + carry
        var digit = number / 10
        rest[0] = number % 10
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if (digit == 10) {
            digit = 0
            var last = done - 1
            while (digits[last] == '9') digits[last--] = '0'
            digits[last]++
        }
        digits[done] = '0' + digit
    }
    return digits.concatToString(0, n)
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
fun nineDigitsAtATime(n: Int): String {
    val passes = (n + 7) / 9 + 1
    val rest = IntArray(passes * 30 + 10) { 2 }
    val groups = LongArray(passes)
    for (done in 0..<passes) {
        var carry = 0L
        for (i in (passes - done) * 30 + 9 downTo 1) {
            val number = rest[i] * BILLION + carry
            val whole = number / (2 * i + 1)
            rest[i] = (number - whole * (2 * i + 1)).toInt()
            carry = whole * i
        }
        if (done == 0) {
            carry += 2 * BILLION // the first group is 3141592653
        } else if (carry >= BILLION) {
            carry -= BILLION
            var last = done - 1
            while (groups[last] == BILLION - 1) groups[last--] = 0
            groups[last]++
        }
        groups[done] = carry
    }
    return groups.joinToString("") { it.toString().padStart(9, '0') }.take(n)
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
fun addTerms(a: Long, b: Long): Triple<BigInteger, BigInteger, BigInteger> {
    if (b - a <= 8) {
        var p = BigInteger.ONE
        var q = BigInteger.ONE
        var t = BigInteger.ZERO
        for (k in a..<b) {
            if (k > 0) {
                p *= ((6 * k - 5) * (2 * k - 1) * (6 * k - 1)).toBigInteger()
                val factor = (k * k * k).toBigInteger() * 10939058860032000.toBigInteger()
                q *= factor
                t *= factor
            }
            val term = p * (545140134 * k + 13591409).toBigInteger()
            if (k % 2 == 1L) t -= term else t += term
        }
        return Triple(p, q, t)
    }
    val middle = (a + b) / 2
    val (p1, q1, t1) = addTerms(a, middle)
    val (p2, q2, t2) = addTerms(middle, b)
    return Triple(p1 * p2, q1 * q2, t1 * q2 + p1 * t2)
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
fun allAtOnce(n: Int): String {
    val (_, q, t) = addTerms(0, n / 14 + 2L)
    val root = (BigInteger.TEN.pow(2 * n + 10) * 10005.toBigInteger()).sqrt() // has 6 digits more than needed
    return (root * 426880.toBigInteger() * q / (t * 1_000_000.toBigInteger())).toString()
}

fun report(name: String, n: Int, piDigits: (Int) -> String) {
    val start = System.nanoTime()
    val digits = piDigits(n)
    val ms = (System.nanoTime() - start) / 1e6
    println("$name, $n digits: ends in ${digits.takeLast(10)}, sum of the digits = ${digits.sumOf { it - '0' }}")
    System.err.println("%s, %d digits: %.3f ms".format(Locale.ROOT, name, n, ms))
}

fun main() {
    report("One digit at a time", 1000, ::oneDigitAtATime)
    report("Nine digits at a time", 1000, ::nineDigitsAtATime)
    report("All at once", 1000, ::allAtOnce)
    report("All at once", 10000, ::allAtOnce)
}
