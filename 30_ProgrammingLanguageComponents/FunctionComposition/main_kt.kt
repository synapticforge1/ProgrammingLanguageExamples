// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (the RC code has a missing parenthesis in compose; fixed). See ATTRIBUTION.md.
import kotlin.math.*

fun <T, V, R> compose(f: (V) -> R,  g: (T) -> V): (T) -> R  = { f(g(it)) }

fun main() {
   val fs = listOf(
       compose({ x: Double -> sin(x) }, { x: Double -> asin(x) }),
       compose({ x: Double -> cos(x) }, { x: Double -> acos(x) }),
       compose({ x: Double -> x.pow(3.0) }, { x: Double -> x.pow(1.0 / 3.0) }),
   )
   println(fs.joinToString(", ", "[", "]") { java.math.BigDecimal(it(0.5)).round(java.math.MathContext(14, java.math.RoundingMode.HALF_EVEN)).toDouble().toString() })  // each value rounded to 14 significant digits, a tie to the even digit (D74; String.format would round a tie up)
}
