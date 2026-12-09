// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py; times go to stderr). See ATTRIBUTION.md.
import java.lang.management.ManagementFactory
import java.lang.management.ThreadMXBean

const val REPS = 10000
var sink = 0L

fun nothing() {}

fun identity(x: Int): Int = x

fun qsort(l: List<Int>): List<Int> =
    if (l.size > 1) qsort(l.drop(1).filter { it < l[0] }) + l[0] + qsort(l.drop(1).filter { it >= l[0] }) else l

// microseconds per call of f, measured with the thread's CPU time as in the Rosetta Code solution
fun usec(threadMX: ThreadMXBean, f: () -> Unit): Double {
    val start = threadMX.currentThreadCpuTime
    repeat(REPS) { f() }
    val end = threadMX.currentThreadCpuTime
    return (end - start) / 1000.0 / REPS
}

fun main() {
    val threadMX = ManagementFactory.getThreadMXBean()
    threadMX.isThreadCpuTimeEnabled = true

    println("nothing() -> none")
    System.err.println("nothing() takes ${usec(threadMX) { nothing() }} microseconds per call")
    println("identity(1) -> ${identity(1)}")
    System.err.println("identity(1) takes ${usec(threadMX) { sink += identity(1) }} microseconds per call")
    println("pow(2, 30) -> ${Math.pow(2.0, 30.0).toLong()}")
    System.err.println("pow(2, 30) takes ${usec(threadMX) { sink += Math.pow(2.0, 30.0).toLong() }} microseconds per call")
    for (n in 0..9) {
        println("qsort(range($n)) -> ${qsort((0 until n).toList())}")
        System.err.println("qsort(range($n)) takes ${usec(threadMX) { sink += qsort((0 until n).toList()).size }} microseconds per call")
    }
}
