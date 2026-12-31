// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (rsc/subleqCode.txt). See ATTRIBUTION.md.
import java.io.File

fun subleq(program: String) {
    val words = program.split(' ').map { it.toInt() }.toTypedArray()
    val sb = StringBuilder()
    var ip = 0
    while (true) {
        val a = words[ip]
        val b = words[ip + 1]
        var c = words[ip + 2]
        ip += 3
        if (a < 0) {
            print("Enter a character : ")
            words[b] = readLine()!![0].code
        }
        else if (b < 0) { 
            sb.append(words[a].toChar())
        }
        else {
            words[b] -= words[a]
            if (words[b] <= 0) ip = c 
            if (ip < 0) break                
        }
    }
    print(sb) 
}

fun main(args: Array<String>) {
    // rsc/subleqCode.txt: the number of words, then the words
    val program = File("rsc/subleqCode.txt").readText().trim().split(Regex("\\s+")).drop(1).joinToString(" ")
    subleq(program)
}
