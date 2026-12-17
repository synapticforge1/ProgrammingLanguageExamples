// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_java.java (the Rosetta Code Kotlin solution targets Kotlin/JS and cannot run on the JVM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Uses Java reflection to invoke the method by its run-time name.
class Example {
    fun foo(x: Int): Int = 42 + x
}

fun main() {
    val example = Example()
    val name = "foo"
    val meth = example.javaClass.getMethod(name, Int::class.javaPrimitiveType)
    println(meth.invoke(example, 5)) // 47
}
