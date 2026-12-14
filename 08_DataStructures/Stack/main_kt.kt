// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with a main for the shared test data. See ATTRIBUTION.md.
class Stack<E> {
    private val data = mutableListOf<E>()

    val size get() = data.size

    val empty get() = size == 0

    fun push(element: E) = data.add(element)

    fun pop(): E {
        if (empty) throw RuntimeException("Can't pop elements from an empty stack")
        return data.removeAt(data.lastIndex)
    }

    val top: E
        get() {
            if (empty) throw RuntimeException("Empty stack can't have a top element")
            return data.last()
        }

    fun clear() = data.clear()

    override fun toString() = data.toString()
}

fun main() {
    val s = Stack<Int>()
    println("empty: ${s.empty}")
    for (i in 1..3) {
        s.push(i)
        println("push $i")
    }
    println("empty: ${s.empty}")
    while (!s.empty) println("pop ${s.pop()}")
    println("empty: ${s.empty}")
}
