// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated to run as a plain JVM Query process. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
// The RC version is Kotlin/Native and fills a C buffer through CPointer; here the buffer is a ByteArray.
fun query(data: ByteArray, length: IntArray): Int {
    val s = "Here am I"
    val strLen = s.length
    val bufferSize = length[0]
    if (strLen > bufferSize) return 0  // buffer not large enough
    for (i in 0 until strLen) data[i] = s[i].code.toByte()
    length[0] = strLen
    return 1
}

fun main() {
    val size = readLine()?.trim()?.toIntOrNull() ?: return
    val data = ByteArray(maxOf(size, 0))
    val length = intArrayOf(size)
    if (query(data, length) != 0)
        println(String(data, 0, length[0], Charsets.UTF_8))
}
