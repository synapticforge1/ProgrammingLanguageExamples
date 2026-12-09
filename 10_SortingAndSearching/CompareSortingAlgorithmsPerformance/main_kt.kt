// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import kotlin.system.measureNanoTime

typealias Sorter = (IntArray) -> Unit

fun onesSeq(n: Int) = IntArray(n) { 1 }

fun ascendingSeq(n: Int) = IntArray(n) { it + 1 }

// Fixed-seed LCG instead of java.util.Random so every language produces the same sequence
fun shuffledSeq(n: Int): IntArray {
    var state = 12345
    return IntArray(n) {
        state = (state * 1103515245 + 12345) and 0x7fffffff
        1 + (state shr 8) % (10 * n)
    }
}

fun bubbleSort(a: IntArray) {
    var n = a.size
    do {
        var n2 = 0
        for (i in 1 until n) {
            if (a[i - 1] > a[i]) {
                val tmp = a[i]
                a[i] = a[i - 1]
                a[i - 1] = tmp
                n2 = i
            }
        }
        n = n2
    } while (n != 0)
}

fun insertionSort(a: IntArray) {
    for (index in 1 until a.size) {
        val value = a[index]
        var subIndex = index - 1
        while (subIndex >= 0 && a[subIndex] > value) {
            a[subIndex + 1] = a[subIndex]
            subIndex--
        }
        a[subIndex + 1] = value
    }
}

fun quickSort(a: IntArray) {
    fun sorter(first: Int, last: Int) {
        if (last - first < 1) return
        val pivot = a[first + (last - first) / 2]
        var left = first
        var right = last
        while (left <= right) {
            while (a[left] < pivot) left++
            while (a[right] > pivot) right--
            if (left <= right) {
                val tmp = a[left]
                a[left] = a[right]
                a[right] = tmp
                left++
                right--
            }
        }
        if (first < right) sorter(first, right)
        if (left < last) sorter(left, last)
    }
    sorter(0, a.lastIndex)
}

fun radixSort(a: IntArray) {
    val tmp = IntArray(a.size)
    for (shift in 31 downTo 0) {
        tmp.fill(0)
        var j = 0
        for (i in 0 until a.size) {
            val move = (a[i] shl shift) >= 0
            val toBeMoved = if (shift == 0) !move else move
            if (toBeMoved)
                tmp[j++] = a[i]
            else {
                a[i - j] = a[i]
            }
        }
        for (i in j until tmp.size) tmp[i] = a[i - j]
        for (i in 0 until a.size) a[i] = tmp[i]
    }
}

val gaps = listOf(701, 301, 132, 57, 23, 10, 4, 1)  // Marcin Ciura's gap sequence

fun shellSort(a: IntArray) {
    for (gap in gaps) {
        for (i in gap until a.size) {
            val temp = a[i]
            var j = i
            while (j >= gap && a[j - gap] > temp) {
                a[j] = a[j - gap]
                j -= gap
            }
            a[j] = temp
        }
    }
}

fun main() {
    val lengths = listOf(1, 10, 100, 300)
    val sorts = listOf<Sorter>(
        ::bubbleSort, ::insertionSort, ::quickSort, ::radixSort, ::shellSort
    )
    val sortTitles = listOf("Bubble", "Insert", "Quick", "Radix", "Shell")
    val seqTitles = listOf("All Ones", "Ascending", "Random")
    for (n in lengths) {
        val seqs = listOf(onesSeq(n), ascendingSeq(n), shuffledSeq(n))
        for (i in seqs.indices) {
            for (j in sorts.indices) {
                val seq = seqs[i].copyOf()
                val nanos = measureNanoTime { sorts[j](seq) }
                val ok = (1 until seq.size).all { seq[it - 1] <= seq[it] }
                println("${seqTitles[i]} ${sortTitles[j]} n=$n sorted=$ok sum=${seq.sum()}")
                System.err.println("time ${seqTitles[i]} ${sortTitles[j]} n=$n: ${nanos / 1000} us")
            }
        }
    }
}
