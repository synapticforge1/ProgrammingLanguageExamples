// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_java.java (the Rosetta Code Kotlin solution uses Kotlin/Native cinterop pointers, which the JVM toolchain here lacks). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Cell(var value: Int)

fun foo(s: String) = println(s)

fun main() {
    val d = Cell(10)
    println(d.value)

    val b = arrayOf<(String) -> Unit>(::foo) // a function reference in an array
    b[0]("foo")

    val variable = Cell(3)
    var pointer = variable // another reference to the same object
    println("var = ${variable.value}, *pointer = ${pointer.value}")
    pointer.value = 42
    println("after *pointer = 42: var = ${variable.value}")
    val other = Cell(7)
    pointer = other
    println("pointer rebound to other: *pointer = ${pointer.value}")

    val array = intArrayOf(1, 2, 3, 7)
    val offset = 3 // the JVM has no pointer arithmetic: an index plays the offset
    println("element 4 through an array pointer: ${array[offset]}")

    val x = Cell(0)
    val alias = x
    x.value = 5
    println("alias of an object sees the change: ${alias.value}")

    val arr = intArrayOf(1, 2, 3)
    val same = arr
    arr[0] = 99
    val copy = arr.copyOf()
    arr[1] = 77
    println("arr = ${arr.joinToString(" ")}, alias = ${same.joinToString(" ")}, copy = ${copy.joinToString(" ")}")

    val nothing: Cell? = null
    println("pointer is null: ${nothing == null}")
}
