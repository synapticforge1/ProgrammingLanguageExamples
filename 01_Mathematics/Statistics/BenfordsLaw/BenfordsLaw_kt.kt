import kotlin.math.log10
import kotlin.random.Random

val expected = List(9) { d -> log10(1 + 1.0 / (d + 1)) }

fun fib(): Sequence<Int> {
    return generateSequence(Pair(1, 1)) { Pair(it.second, it.first + it.second) }.map { it.first }
}

fun powerOfThrees(): Sequence<Int> {
    return generateSequence(0) { it + 1 }.map { Math.pow(3.0, it.toDouble()).toInt() }
}

fun heads(s: Sequence<Int>): Sequence<Int> {
    return s.map { it.toString().first().toString().toInt() }
}

fun showDist(title: String, s: Sequence<Int>) {
    val c = s.groupingBy { it }.eachCount()
    val size = c.values.sum()
    val res = (1..9).map { d -> c[d]?.div(size.toDouble()) ?: 0.0 }
    println("\n$title Benfords deviation")
    res.zip(expected).forEach { (r, e) ->
        println("%5.1f%% %5.1f%%  %5.1f%%".format(r * 100, e * 100, kotlin.math.abs(r - e) * 100))
    }
}

fun rand1000(): Sequence<Int> {
    return generateSequence { Random.nextInt(1, 9999) }
}

fun main() {
    showDist("fibbed", heads(fib()).take(1000))
    showDist("threes", heads(powerOfThrees()).take(1000))
    showDist("random", heads(rand1000()).take(10000))
}


