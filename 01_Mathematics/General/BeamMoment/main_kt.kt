// Original example from this collection (not a Rosetta Code task): Beam moment
// Existing Kotlin version from this collection (written before the 18-language conversion).
// Changed (D93): prints four beams with 6 decimals; it printed the first one in the language's default format.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
import java.util.Locale

fun mom(w: Double, l: Double): Double {
    return w * l * l / 8.0
}

fun main() {
    for ((w, l) in listOf(100.0 to 10.0, 20.0 to 6.0, 12.5 to 4.0, 1.5 to 0.5)) {
        println("w = %f, l = %f: moment = %f".format(Locale.ROOT, w, l, mom(w, l)))
    }
}
