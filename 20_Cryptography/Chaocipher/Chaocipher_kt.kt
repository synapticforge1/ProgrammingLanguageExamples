fun main() {
    val lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
    val ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC"
    val msg = "WELLDONEISBETTERTHANWELLSAID"
    println("L: $lalpha")
    println("R: $ralpha")
    println("I: $msg")
    println("O: ${doChao(msg, lalpha, ralpha, 1, 0)}\n")
    doChao(msg, lalpha, ralpha, 1, 1)
}

fun doChao(msg: String, lalpha: String, ralpha: String, en: Int = 1, show: Int = 0): String {
    var msg = correctCase(msg)
    var out = ""
    var lalphaVar = lalpha
    var ralphaVar = ralpha
    if (show == 1) {
        println("=".repeat(54))
        println("          left:" + " ".repeat(21) + "right: ")
        println("=".repeat(54))
        println("$lalphaVar $ralphaVar\n")
    }
    for (L in msg) {
        if (en == 1) {
            val (newLalpha, newRalpha) = rotateWheels(lalphaVar, ralphaVar, L)
            lalphaVar = newLalpha
            ralphaVar = newRalpha
            out += lalphaVar[0]
        } else {
            val (newRalpha, newLalpha) = rotateWheels(ralphaVar, lalphaVar, L)
            ralphaVar = newRalpha
            lalphaVar = newLalpha
            out += ralphaVar[0]
        }
        val (scrambledLalpha, scrambledRalpha) = scrambleWheels(lalphaVar, ralphaVar)
        lalphaVar = scrambledLalpha
        ralphaVar = scrambledRalpha
        if (show == 1) {
            println("$lalphaVar $ralphaVar")
        }
    }
    return out
}

fun correctCase(string: String): String {
    return string.filter { it.isLetter() }.uppercase()
}

fun rotateWheels(lalph: String, ralph: String, key: Char): Pair<String, String> {
    val newin = ralph.indexOf(key)
    return permu(lalph, newin) to permu(ralph, newin)
}

fun permu(alp: String, num: Int): String {
    return alp.substring(num) + alp.substring(0, num).reversed()
}

fun scrambleWheels(lalph: String, ralph: String): Pair<String, String> {
    val lalphVar = lalph[0] + lalph.substring(2, 14) + lalph[1] + lalph.substring(14)
    val ralphVar = ralph.substring(1, 3) + ralph.substring(4, 15) + ralph[3] + ralph.substring(15) + ralph[0]
    return lalphVar to ralphVar
}