// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to also show an inline function and a DSL. See ATTRIBUTION.md.
infix fun Double.pwr(exp: Double) = Math.pow(this, exp)

// A type-safe builder: a lambda with receiver turns code blocks into new syntax.
class Html { val parts = mutableListOf<String>(); fun li(s: String) { parts.add("<li>$s</li>") } }
fun ul(body: Html.() -> Unit): String = Html().apply(body).parts.joinToString("", "<ul>", "</ul>")

inline fun repeatTwice(block: () -> Unit) { block(); block() }

fun main(args: Array<String>) {
   val d = 2.0 pwr 8.0
   println(d)
   println(ul { li("one"); li("two") })
   var n = 0
   repeatTwice { n += 5 }
   println(n)
}
