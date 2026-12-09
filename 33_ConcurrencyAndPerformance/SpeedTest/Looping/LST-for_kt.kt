import kotlin.time.*

fun main() {
    val timeSource = TimeSource.Monotonic
    val st = timeSource.markNow()
    for (x in 1..100000) {
        print("${x} ")
    }
    println()
    println(timeSource.markNow()-st)
}