// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Triples1 is the RC solution; Triples2 (a sequence builder) and Triples3 (filter a product) are added.
fun pythagoreanTriples(n: Int) = 
    (1..n).flatMap { 
        x -> (x..n).flatMap { 
            y -> (y..n).filter {
                z ->  x * x + y * y == z * z 
            }.map { Triple(x, y, it) } 
        }
    }

fun show(label: String, ts: List<Triple<Int, Int, Int>>) =
    println("$label: [" + ts.joinToString(", ") { "(${it.first}, ${it.second}, ${it.third})" } + "]")

fun main(args: Array<String>) {
    val n = 20
    show("Triples1", pythagoreanTriples(n))

    val gen = sequence {
        for (x in 1..n) for (y in x..n) for (z in y..n)
            if (x * x + y * y == z * z) yield(Triple(x, y, z))
    }
    show("Triples2", gen.toList())

    val all = (1..n).flatMap { a -> (1..n).flatMap { b -> (1..n).map { c -> Triple(a, b, c) } } }
    show("Triples3", all.filter { (a, b, c) -> a * a + b * b == c * c && a <= b && b <= c })
}
