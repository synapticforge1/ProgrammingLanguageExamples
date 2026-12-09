// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
import java.util.concurrent.atomic.AtomicLong
import kotlin.concurrent.thread

fun partial(n: Long, a1: Long): Long {
    var acc = 0L
    val r1 = n - a1
    var a2 = a1
    while (a2 <= r1 / 7) {
        val r2 = r1 - a2
        val x2 = a1 xor a2
        var a3 = a2
        while (a3 <= r2 / 6) {
            val r3 = r2 - a3
            val x3 = x2 xor a3
            var a4 = a3
            while (a4 <= r3 / 5) {
                val r4 = r3 - a4
                val x4 = x3 xor a4
                var a5 = a4
                while (a5 <= r4 / 4) {
                    val r5 = r4 - a5
                    val x5 = x4 xor a5
                    var a6 = a5
                    while (a6 <= r5 / 3) {
                        val r6 = r5 - a6
                        val x6 = x5 xor a6
                        var a7 = a6
                        while (a7 <= r6 / 2) {
                            val a8 = r6 - a7
                            acc += x6 xor a7 xor a8
                            a7++
                        }
                        a6++
                    }
                    a5++
                }
                a4++
            }
            a3++
        }
        a2++
    }
    return acc
}

fun calcN(n: Long) {
    val t1 = System.nanoTime()
    val maxA1 = n / 8
    val next = AtomicLong(0)
    val total = AtomicLong(0)
    val pool = List(Runtime.getRuntime().availableProcessors()) {
        thread {
            var sum = 0L
            while (true) {
                val a1 = next.incrementAndGet()
                if (a1 > maxA1) break
                sum += partial(n, a1)
            }
            total.addAndGet(sum)
        }
    }
    pool.forEach { it.join() }
    println("n = $n, ans = ${total.get()}")
    System.err.println("n = $n, cost = ${"%.6f".format((System.nanoTime() - t1) / 1e9)}s")
}

fun main() {
    for (n in longArrayOf(100, 160, 300, 400, 500, 600)) calcN(n)
}
