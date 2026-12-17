// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main(args: Array<String>) {
    /* mutable variables */
    var example1: Any = 3        // RC: var l =  4L
    var example2 = 3.0           // type inferred to be Double
    var example3: Boolean        // type specified as Boolean, not initialized immediately
    val example4 = "hello"       // read-only variable

    example3 = true              // now initialized
    println("$example1 $example2 ${if (example3) "True" else "False"} $example4")

    example1 = "goodbye"         // OK as the variable has type Any
    println("$example1 $example2 ${if (example3) "True" else "False"} $example4")
}
