// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for the shared test data (Long arithmetic, same parallel stream). See ATTRIBUTION.md.
import java.util.stream.Collectors

/* returns the number itself, its smallest prime factor and all its prime factors */
fun primeFactorInfo(n: Long): Triple<Long, Long, List<Long>> {
    if (n <= 1) throw IllegalArgumentException("Number must be more than one")
    if (isPrime(n)) return Triple(n, n, listOf(n))
    val factors = mutableListOf<Long>()
    var factor = 2L
    var nn = n
    while (true) {
        if (nn % factor == 0L) {
            factors.add(factor)
            nn /= factor
            if (nn == 1L) return Triple(n, factors.min(), factors)
            if (isPrime(nn)) factor = nn
        }
        else if (factor >= 3) factor += 2
        else factor = 3
    }
}

fun isPrime(n: Long): Boolean {
    if (n < 2) return false
    if (n % 2 == 0L) return n == 2L
    if (n % 3 == 0L) return n == 3L
    var d = 5L
    while (d * d <= n) {
        if (n % d == 0L) return false
        d += 2
        if (n % d == 0L) return false
        d += 4
    }
    return true
}

fun main() {
    val numbers = listOf(
        112272537195293L,
        112582718962171L,
        112272537095293L,
        115280098190773L,
        115797840077099L,
        1099726829285419L
    )
    println("For these numbers:")
    for (n in numbers) println(n)

    // parallel stream; collect() keeps the encounter order of the list
    val info = numbers.stream()
                      .parallel()
                      .map { primeFactorInfo(it) }
                      .collect(Collectors.toList())
    val best = info.maxWith(compareBy({ it.second }, { it.first }))
    println("The one with the largest minimum prime factor is ${best.first}:")
    println("All its prime factors in order are: ${best.third}")
}
