// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the inner/middle/outer calls. The frames are the JVM's own (the file-level class is Main_ktKt). See ATTRIBUTION.md.
fun inner() {
    println(Throwable().stackTrace.joinToString("\n"))
}

fun middle() { inner() }

fun outer() { middle() }

fun main(args: Array<String>) {
    outer()
    println("\nContinuing ... ")
}
