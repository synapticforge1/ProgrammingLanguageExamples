// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with a main that shows more annotations. See ATTRIBUTION.md.
@file:Suppress("UNUSED_VARIABLE")

@Suppress("UNUSED_VARIABLE")
fun suppressed() {
    val s = "To be suppressed"
}

@Deprecated("use newName", ReplaceWith("newName()"))
fun oldName(): String = "oldName called"

fun newName(): String = "newName called"

object Util {
    @JvmStatic
    fun twice(x: Int): Int = 2 * x
}

@Suppress("DEPRECATION")
fun main(args: Array<String>) {
    suppressed()
    println("@Suppress(\"UNUSED_VARIABLE\") applied to suppressed() and to the file")
    println(oldName())
    println(newName())
    println("@JvmStatic Util.twice(21) = " + Util.twice(21))
}
