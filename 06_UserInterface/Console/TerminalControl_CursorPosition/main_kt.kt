// Rosetta Code: Terminal control/Cursor positioning - https://rosettacode.org/wiki/Terminal_control/Cursor_positioning
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output (no screen clear). See ATTRIBUTION.md.
// version 1.1.2

fun main(args: Array<String>) {
    print("\u001B[6;3HHello\n")
}
