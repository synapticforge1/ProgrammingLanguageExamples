// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), updated for the shared output (reads LINES and COLUMNS as it does; D65: fallback 80 x 25 when stdout is not a console or they are unset). See ATTRIBUTION.md.
fun main() {
    var lines = 25
    var columns = 80
    if (System.console()?.isTerminal == true) {
        // Needs 'export COLUMNS LINES' in the shell before running, as the Rosetta Code page says.
        lines = System.getenv("LINES")?.toIntOrNull() ?: lines
        columns = System.getenv("COLUMNS")?.toIntOrNull() ?: columns
    }
    println("($columns, $lines)")
}
