// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Kotlin's assert is checked only when the JVM runs with -ea; check() (see the RC page) is always checked.
fun main() {
   val a = 42
   assert(a == 42)
   println("Assertion passed: the value is 42")
}
