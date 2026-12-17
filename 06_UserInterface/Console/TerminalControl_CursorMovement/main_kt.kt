// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output (D65: no pauses, 80 x 24 fallback). See ATTRIBUTION.md.
const val ESC = "\u001B"  // escape code

fun main(args: Array<String>) {
    print("$ESC[2J")     // clear terminal first
    print("$ESC[10;10H") // move cursor to (10, 10) say
    val aecs = arrayOf(
        "[1D",    // left
        "[1C",    // right
        "[1A",    // up
        "[1B",    // down
        "[1G",    // line start
        "[80G",   // line end - fallback width 80
        "[H",     // top left
        "[24;80H" // bottom right - fallback 80 x 24 terminal
    )
    for (aec in aecs) {
        print("$ESC$aec")
    }
    println()
}
