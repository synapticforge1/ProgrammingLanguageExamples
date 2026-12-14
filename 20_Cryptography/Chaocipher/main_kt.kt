// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
enum class Mode { ENCRYPT, DECRYPT }

object Chao {
    val lAlphabet = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
    val rAlphabet = "PTLNBQDEOYSFAVZKGJRIHWXUMC"

    fun exec(text: String, mode: Mode, showSteps: Boolean = false): String {
        var left  = lAlphabet
        var right = rAlphabet
        val eText = CharArray(text.length)
        val temp  = CharArray(26)

        if (showSteps) {
            println("======================================================")
            println("          left:                     right: ")
            println("======================================================")
            println("$left $right\n")
        }
        for (i in 0 until text.length) {
            var index: Int
            if (mode == Mode.ENCRYPT) {
                index = right.indexOf(text[i])
                eText[i] = left[index]
            }
            else {
                index = left.indexOf(text[i])
                eText[i] = right[index]
            }

            // permute left

            for (j in index..25) temp[j - index] = left[j]
            for (j in 0 until index) temp[26 - index + j] = left[j]
            var store = temp[1]
            for (j in 2..13) temp[j - 1] = temp[j]
            temp[13] = store
            left = String(temp)

            // permute right

            for (j in index..25) temp[j - index] = right[j]
            for (j in 0 until index) temp[26 - index + j] = right[j]
            store = temp[0]
            for (j in 1..25) temp[j - 1] = temp[j]
            temp[25] = store
            store = temp[2]
            for (j in 3..13) temp[j - 1] = temp[j]
            temp[13] = store
            right = String(temp)

            if (showSteps) println("$left $right")
        }

        return String(eText)
    }
}

fun main(args: Array<String>) {
    val plainText = "WELLDONEISBETTERTHANWELLSAID"
    println("L: ${Chao.lAlphabet}")
    println("R: ${Chao.rAlphabet}")
    println("I: $plainText")
    val cipherText = Chao.exec(plainText, Mode.ENCRYPT)
    println("O: $cipherText\n")
    Chao.exec(plainText, Mode.ENCRYPT, true)
    val plainText2 = Chao.exec(cipherText, Mode.DECRYPT)
    println("\nD: $plainText2")
}
