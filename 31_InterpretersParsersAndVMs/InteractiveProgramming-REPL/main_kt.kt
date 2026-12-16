// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Interactive session (D54):
//    c:\kotlin-compiler-1.0.6>kotlinc
//    Welcome to Kotlin version 1.0.6-release-127 (JRE 1.8.0_31-b13)
//    Type :help for help, :quit for quit
//    >>> fun f(s1: String, s2: String, sep: String) = s1 + sep + sep + s2
//    >>> f("Rosetta", "Code", ":")
//    Rosetta::Code
//    >>> :quit
// This program runs the same definition and call as a file.

fun f(s1: String, s2: String, sep: String) = s1 + sep + sep + s2

fun main() {
    println(f("Rosetta", "Code", ":"))
}
