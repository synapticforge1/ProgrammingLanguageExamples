class Combo<T>(private val chunkLen: Int, private val data: List<T>) : Iterator<List<T>> {
    private val dataLen = data.size
    private val min = (1 shl chunkLen) - 1
    private var mask = (1 shl dataLen) - (1 shl (dataLen - chunkLen))

    override fun hasNext(): Boolean {
        while (mask >= min) {
            if (Integer.bitCount(mask) == chunkLen) {
                return true
            }
            mask--
        }
        return false
    }

    override fun next(): List<T> {
        if (!hasNext()) throw NoSuchElementException()
        val b = mask.toString(2).padStart(dataLen, '0')
        val chunk = b.mapIndexedNotNull { index, c -> if (c == '1') data[index] else null }
        mask--
        return chunk
    }
}

fun main() {
    val v1 = listOf(1, 2, 3, 4, 5)
    val combo1 = Combo(3, v1)
    while (combo1.hasNext()) {
        println(combo1.next())
    }

    val v2 = listOf("A", "B", "C", "D", "E")
    val combo2 = Combo(3, v2)
    while (combo2.hasNext()) {
        println(combo2.next())
    }
}