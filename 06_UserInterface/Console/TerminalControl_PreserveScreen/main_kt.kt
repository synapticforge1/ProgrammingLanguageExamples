// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3) (D65: no sleep, countdown lines match the shared output). See ATTRIBUTION.md.
const val ESC = "\u001B"

fun main(args: Array<String>) {
    print("$ESC[?1049h$ESC[H\n")
    print("Alternate buffer!\n")
    for(i in 5 downTo 1) {
        print("Going back in: $i\n")
    }
    print("$ESC[?1049l\n")
}
