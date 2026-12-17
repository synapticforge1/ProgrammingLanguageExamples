// Rosetta Code: Terminal control/Display an extended character - https://rosettacode.org/wiki/Terminal_control/Display_an_extended_character
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to print the pound sign as UTF-8 bytes. See ATTRIBUTION.md.
// version 1.1.2
import java.io.PrintStream

fun main(args:Array<String>) = PrintStream(System.out, true, "UTF-8").print("£\n")
