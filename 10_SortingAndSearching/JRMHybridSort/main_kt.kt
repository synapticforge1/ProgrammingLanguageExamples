// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or IntArray.sort() (java.util.Arrays.sort) otherwise.
import kotlin.system.exitProcess

fun builtinSort(a: IntArray) = a.sort()

fun radixSort(a: IntArray, mx: Int) {
    val n = a.size
    var src = a
    var dst = IntArray(n)
    var shift = 0
    while (shift < 32 && (mx shr shift) > 0) {
        val cnt = IntArray(257)
        for (i in 0 until n) cnt[((src[i] shr shift) and 255) + 1]++
        for (i in 0 until 256) cnt[i + 1] += cnt[i]
        for (i in 0 until n) {
            val k = (src[i] shr shift) and 255
            dst[cnt[k]++] = src[i]
        }
        val t = src; src = dst; dst = t
        shift += 8
    }
    if (src !== a) src.copyInto(a)
}

fun engineSort(a: IntArray) {
    val n = a.size
    var isSorted = true
    var isRev = true
    var mn = a[0]
    var mx = a[0]
    for (i in 1 until n) {
        if (a[i] < a[i - 1]) isSorted = false
        if (a[i] > a[i - 1]) isRev = false
        if (a[i] < mn) mn = a[i]
        if (a[i] > mx) mx = a[i]
    }
    if (isSorted) return
    if (isRev) {
        a.reverse()
        return
    }
    if (mx.toLong() - mn < n.toLong() * 5 && mn >= 0) radixSort(a, mx) else builtinSort(a)
}

fun hybridSort(a: IntArray) {
    val n = a.size
    if (n < 10000) { builtinSort(a); return }
    val f = a[0]
    val m = a[n / 2]
    val l = a[n - 1]
    val structured = (f <= m && m <= l) || (f >= m && m >= l)
    if (structured) builtinSort(a) else engineSort(a)
}

// Park-Miller "minstd": state starts at 1 for each size.
var seed = 0L
fun minstd(): Long {
    seed = seed * 48271L % 2147483647L
    return seed
}

fun makeData(scene: Int, size: Int): IntArray {
    seed = 1
    return IntArray(size) { i ->
        when (scene) {
            0 -> 1
            1 -> i
            2 -> (minstd() % (size + 1)).toInt()
            else -> size - i
        }
    }
}

fun pad(s: String, w: Int) = s.padEnd(w)

fun main() {
    val sizes = intArrayOf(1000, 10000, 100000, 1000000)
    val scenes = listOf("ones", "ascending", "random", "descending")
    val names = listOf("IntArray_sort_builtin", "RADIX_ENGINE", "KT_HYBRID")
    System.err.println(pad("Algorithm", 20) + sizes.joinToString("") { " " + pad(it.toString(), 10) })
    for (sc in 0 until 4) {
        System.err.println("\n--- Data: ${scenes[sc]} ---")
        val first = arrayOfNulls<IntArray>(4)  // the first algorithm's result for each size
        val agree = BooleanArray(4) { true }   // every result so far sorted and equal to the first
        for (al in 0 until 3) {
            val row = StringBuilder(pad(names[al], 20))
            for (si in 0 until 4) {
                val n = sizes[si]
                val d = makeData(sc, n)
                var sum = 0L
                for (v in d) sum += v
                val t0 = System.nanoTime()
                when (al) {
                    0 -> builtinSort(d)
                    1 -> engineSort(d)
                    else -> hybridSort(d)
                }
                val t1 = System.nanoTime()
                var sum2 = 0L
                for (i in 0 until n) {
                    sum2 += d[i]
                    if (i > 0 && d[i] < d[i - 1]) agree[si] = false
                }
                if (sum != sum2) agree[si] = false
                if (al == 0) first[si] = d
                else if (!d.contentEquals(first[si]!!)) agree[si] = false
                row.append(pad("%.4f".format((t1 - t0) / 1e9), 11))
            }
            System.err.println(row)
        }
        for (si in 0 until 4) {
            val n = sizes[si]
            if (!agree[si]) { println("MISMATCH in ${scenes[sc]} $n"); exitProcess(1) }
            val f = first[si]!!
            var sum = 0L
            for (v in f) sum += v
            println("%-10s %7d: sorted, sum %d, min %d, max %d".format(scenes[sc], n, sum, f[0], f[n - 1]))
        }
    }
    println("All sorts agree.")
}
