// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fun bits(n: Int): String = n.toUInt().toString(2).padStart(32, '0')

fun main() {
    for (n in intArrayOf(0, 1, -1, 42, -42, 2147483647, Int.MIN_VALUE)) {
        val plusOne = n.inv() + 1
        println("n=$n bits=${bits(n)} flipped=${bits(n.inv())} plus_one=${bits(plusOne)} result=$plusOne")
    }
}
