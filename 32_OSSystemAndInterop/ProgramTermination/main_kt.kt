// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is a JVM shutdown hook; System.exit(0) runs it, so the line after exit never prints.
fun main() {
    val problem = true
    Runtime.getRuntime().addShutdownHook(Thread { println("Cleanup: exit handler ran") })
    println("The program is running")
    if (problem) {
        println("A problem occurred: exiting early with status 0")
        System.exit(0)
    }
    println("This line won't be printed")
}
