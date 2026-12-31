// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads args[0] or rsc/input.txt.
import java.io.File

fun main(args: Array<String>) {
    val input = File(if (args.isNotEmpty()) args[0] else "rsc/input.txt").readText()
    val output = Regex("""(\s)include\("([^"]+)"\)(\s)""").replace(input) { m ->
        try {
            m.groupValues[1] + File(m.groupValues[2]).readText() + m.groupValues[3]
        } catch (y: Exception) {
            System.err.println("Warning: $y")
            m.value
        }
    }
    print(output)
    System.out.flush()
}
