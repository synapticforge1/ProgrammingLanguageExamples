// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// Note (Kotlin): round() sends a half to the even neighbour (2.5 gives 2.0), but roundToLong() sends it up (2.5 gives 3,
// -2.5 gives -2).
import kotlin.math.abs
import kotlin.math.floor
import kotlin.math.log10
import kotlin.math.pow
import kotlin.math.round
import kotlin.math.truncate

fun sciround(value: Double, sigfigs: Int): Double {
    if (value == 0.0) return 0.0
    val sign = if (value < 0) -1 else 1
    val absValue = abs(value)
    val exponent = floor(log10(absValue) + 1).toInt()
    val sigfigp1 = truncate(absValue * 10.0.pow(sigfigs - exponent + 1)).toLong() -
        truncate(absValue * 10.0.pow(sigfigs - exponent)).toLong() * 10
    val sigfig = truncate(absValue * 10.0.pow(sigfigs - exponent)).toLong() -
        truncate(absValue * 10.0.pow(sigfigs - exponent - 1)).toLong() * 10
    val wholenumber = if (sigfigp1 == 5L && sigfig % 2 == 0L)
        floor(absValue * 10.0.pow(sigfigs - exponent))
    else
        round(absValue * 10.0.pow(sigfigs - exponent))
    return sign * wholenumber / 10.0.pow(sigfigs - exponent)
}

fun main() {
    val digt = 10
    val numerators = listOf(
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    )
    for (num in numerators) {
        println(sciround(num / 9.0, digt))
        if (num <= 18) println(sciround(num / 7.0, digt))
    }
}
