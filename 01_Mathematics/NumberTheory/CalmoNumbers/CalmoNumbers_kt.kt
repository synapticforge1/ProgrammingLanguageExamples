import kotlin.math.sqrt

const val LIMIT = 1000

fun isPrime(n: Int): Boolean {
    if (n < 2) return false
    if (n % 2 == 0) return n == 2
    if (n % 3 == 0) return n == 3
    var d = 5
    while (d * d <= n) {
        if (n % d == 0) return false
        d += 2
        if (n % d == 0) return false
        d += 4
    }
    return true
}

fun eligibleDivisors(n: Int): List<Int> {
    if (n < 1) return emptyList()
    val divs = mutableListOf<Int>()
    var k = 1
    if (n % 2 != 0) k = 2
    for (i in k + 1..sqrt(n.toDouble()).toInt() step k) {
        if (n % i == 0) {
            divs.add(i)
            val j = n / i
            if (j != i) divs.add(j)
        }
    }
    if (divs.size > 1) divs.sort()
    return divs
}

fun main() {
    println("Calmo numbers under 1,000:")
    println("Number  Eligible divisors           Partial sums")
    println("------------------------------------------------")

    for (i in 2 until LIMIT) {
        val ed = eligibleDivisors(i)
        if (ed.isEmpty() || ed.size % 3 != 0) continue
        var isCalmo = true
        val ps = mutableListOf<Int>()

        for (j in ed.indices step 3) {
            val sum = ed[j] + ed[j + 1] + ed[j + 2]
            if (!isPrime(sum)) {
                isCalmo = false
                break
            }
            ps.add(sum)
        }

        if (isCalmo) {
            print("%3d     [".format(i))
            for (j in ed.indices) {
                if (j != ed.lastIndex) print("${ed[j]}, ")
                else print(ed[j])
            }
            print("]  \t[")
            for (j in ps.indices) {
                if (j != ps.lastIndex) print("${ps[j]}, ")
                else print(ps[j])
            }
            println("]")
        }
    }
}