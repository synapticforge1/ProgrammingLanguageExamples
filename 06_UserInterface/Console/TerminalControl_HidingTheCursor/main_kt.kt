// Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to D65 (no sleeps). See ATTRIBUTION.md.
fun main() {
    print("\u001B[?25l\n")      // hide cursor
    print("\u001B[?25h\n")      // display cursor
}
