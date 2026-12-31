// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fun F(n: Int, x: Int, y: Int): Int {
    if (n == 0) {
        return x + y
    } else if (y == 0) {
        return x
    }
    return F(n - 1, F(n, x, y - 1), F(n, x, y - 1) + y)
}

fun main() {
    println("F(1,3,3) =  ${F(1, 3, 3)}")
}
