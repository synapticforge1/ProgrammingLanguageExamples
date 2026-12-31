// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (the Rosetta Code Kotlin solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Narcissistics(val maxLen: Int) {
    val power = LongArray(10)
    val dsum = LongArray(maxLen + 1)
    val count = IntArray(10)
    var len = 0
    val results = mutableListOf<Long>()

    fun checkPerm() {
        val out = IntArray(10)
        val s = dsum[0].toString()
        for (d in s) {
            val c = d - '0'
            out[c] += 1
            if (out[c] > count[c]) return
        }
        if (s.length == len) results.add(dsum[0])
    }

    fun narc2(pos: Int, start: Int) {
        if (pos == 0) {
            checkPerm()
            return
        }
        var d = start
        while (true) {
            dsum[pos - 1] = dsum[pos] + power[d]
            count[d] += 1
            narc2(pos - 1, d)
            count[d] -= 1
            if (d == 0) break
            d -= 1
        }
    }

    fun show(n: Int) {
        len = n
        results.clear()
        for (i in power.indices) {
            var p = 1L
            for (j in 0 until n) p *= i
            power[i] = p
        }
        dsum[n] = 0
        narc2(n, 9)
        results.sort()
        val output = StringBuilder("length $n: ")
        for (r in results) output.append(r).append(" ")
        println(output)
    }
}

fun main() {
    val narc = Narcissistics(8)
    for (i in 1..narc.maxLen) narc.show(i)
}
