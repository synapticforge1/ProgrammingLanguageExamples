// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's solve() is kept; each Trio is now sorted, the list is sorted and printed as main_py.py prints it.
val squares13 = mutableMapOf<Int, Int>()
val squares10000 = mutableMapOf<Int, Int>()

class Trio(a: Int, b: Int, c: Int) {
    val sides = listOf(a, b, c).sorted()
    override fun toString() = "(${sides[0]}, ${sides[1]}, ${sides[2]})"
}

fun init() {
    for (i in 1..13) squares13.put(i * i, i)
    for (i in 1..10000) squares10000.put(i * i, i)
}

fun solve(angle :Int, maxLen: Int, allowSame: Boolean): List<Trio> {
    val solutions = mutableListOf<Trio>()
    for (a in 1..maxLen) {
        inner@ for (b in a..maxLen) {
            var lhs = a * a + b * b
            if (angle != 90) {
                when (angle) {
                    60   -> lhs -= a * b
                    120  -> lhs += a * b
                    else -> throw RuntimeException("Angle must be 60, 90 or 120 degrees")
                }
            }
            when (maxLen) {
                13 -> {
                    val c = squares13[lhs]
                    if (c != null) {
                        if (!allowSame && a == b && b == c) continue@inner
                        solutions.add(Trio(a, b, c))
                    }
                }

                10000 -> {
                    val c = squares10000[lhs]
                    if (c != null) {
                        if (!allowSame && a == b && b == c) continue@inner
                        solutions.add(Trio(a, b, c))
                    }
                }

                else -> throw RuntimeException("Maximum length must be either 13 or 10000")
            }
        }
    }
    return solutions.sortedWith(compareBy({ it.sides[0] }, { it.sides[1] }, { it.sides[2] }))
}

fun main(args: Array<String>) {
    init()
    println("Integer triangular triples for sides 1..13:")
    for (angle in intArrayOf(90, 60, 120)) {
        val solutions = solve(angle, 13, true)
        println("  ${angle.toString().padStart(3)} degrees has ${solutions.size} solutions:")
        println("    ${solutions.joinToString(", ", "[", "]")}")
    }
    println("Extra credit: ${solve(60, 10000, false).size}")
}
