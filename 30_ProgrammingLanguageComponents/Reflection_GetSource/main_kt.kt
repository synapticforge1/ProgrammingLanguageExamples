// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_java.java (the Rosetta Code Kotlin solution is Kotlin/JS: js("...") does not exist on the JVM).
// Task text: GFDL 1.3. See ATTRIBUTION.md.
// Kotlin/JVM has no way to get a function's source text; a stack trace gives the file name and line of each frame.
fun hello() {
    val frame = Throwable().stackTrace[0]
    println("File Name   = ${frame.fileName}")
    println("Method Name = ${frame.methodName}")
    println("Line number = ${frame.lineNumber}")
}

fun main() {
    hello()
}
