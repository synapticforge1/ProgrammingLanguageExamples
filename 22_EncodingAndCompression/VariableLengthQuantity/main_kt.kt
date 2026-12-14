// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun Int.toOctets(): ByteArray {
    var s = Integer.toBinaryString(this)
    val r = s.length % 7
    var z = s.length / 7
    if (r > 0) {
        z++
        s = s.padStart(z * 7, '0')
    }
    s = Array(z) { "1" + s.slice(it * 7 until (it + 1) * 7) }.joinToString("")
    s = s.take(s.length - 8) + "0" + s.takeLast(7)
    return ByteArray(z) { Integer.parseInt(s.slice(it * 8 until (it + 1) * 8), 2).toByte() }
}

fun ByteArray.fromOctets(): Int {
    var s = ""
    for (b in this) s += Integer.toBinaryString(b.toInt()).padStart(7, '0').takeLast(7)
    return Integer.parseInt(s, 2)
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
fun octetBits(b: Int): String = Integer.toBinaryString(b and 0xFF).padStart(8, '0')

fun binString(n: Int): String {
    val bits = Integer.toBinaryString(n)
    return bits.padStart((bits.length + 7) / 8 * 8, '0').chunked(8).joinToString("_")
}

// Most significant group first, continuation flag set on all but the first octet.
fun ByteArray.vlqString(): String =
    withIndex().joinToString("_") { (i, b) -> octetBits((b.toInt() and 0x7F) or (if (i > 0) 0x80 else 0)) }

fun main() {
    val tests = intArrayOf(254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff)
    for (test in tests) {
        val ba = test.toOctets()
        println("int: %7d bin: %26s vlq: %35s vlq->int: %7d".format(test, binString(test), ba.vlqString(), ba.fromOctets()))
    }
}
