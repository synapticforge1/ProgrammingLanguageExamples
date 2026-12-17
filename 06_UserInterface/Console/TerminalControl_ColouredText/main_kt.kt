// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Based on the Rosetta Code Kotlin solution (GFDL 1.3) (its ESC constants), adapted to the shared output. See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
const val ESC = "\u001B"
const val RESET = ESC + "[0m"
const val BOLD = ESC + "[1m"
const val NOT_BOLD = ESC + "[22m"

fun line(codes: String, text: String) {
    print(codes + text + RESET + "\n")
}

fun main(args: Array<String>) {
    line(ESC + "[31m", "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic")
    line(ESC + "[44m" + ESC + "[33m", "What a cute console!")
    line("", "This is an " + BOLD + "important" + NOT_BOLD + " word")
    line(ESC + "[33m", "Rosetta Code!")
    line(ESC + "[36m", "Rosetta Code!")
    line(ESC + "[32m", "Rosetta Code!")
    line(ESC + "[35m", "Rosetta Code!")
    line(ESC + "[43m" + ESC + "[34m" + BOLD, " ".repeat(40) + " == Good Bye!")
    System.out.flush()
}
