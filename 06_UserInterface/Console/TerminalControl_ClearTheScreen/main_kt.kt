// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3) (D65: ESC [ 2 J and ESC [ H instead of ESC c). See ATTRIBUTION.md.
fun main(args: Array<String>) {
    print("\u001B[2J\u001B[H")
    System.out.flush()
}
