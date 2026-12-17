// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
enum class Trit {
    TRUE, MAYBE, FALSE;
 
    operator fun not() = when (this) {
        TRUE  -> FALSE
        MAYBE -> MAYBE
        FALSE -> TRUE
    }

    infix fun and(other: Trit) = when (this) {
        TRUE  -> other
        MAYBE -> if (other == FALSE) FALSE else MAYBE
        FALSE -> FALSE
    }

    infix fun or(other: Trit) = when (this) {
        TRUE  -> TRUE
        MAYBE -> if (other == TRUE) TRUE else MAYBE
        FALSE -> other
    }

    infix fun imp(other: Trit) = when (this) {
        TRUE  -> other
        MAYBE -> if (other == TRUE) TRUE else MAYBE
        FALSE -> TRUE
    }

    infix fun eqv(other: Trit) = when (this) {
        TRUE  -> other
        MAYBE -> MAYBE
        FALSE -> !other
    }

    // exclusive-or: the negation of equivalence
    infix fun xor(other: Trit) = !(this eqv other)

    // the operand form pads TRUE to five columns, as the other languages print it
    fun pad() = if (this == TRUE) "TRUE " else name
}

fun main(args: Array<String>) {
    val ta = arrayOf(Trit.FALSE, Trit.TRUE, Trit.MAYBE)

    println()
    println("Trit logical inverse, '~'")
    for (t in ta) println("  ~${t.pad()} = ${!t}")

    println()
    println("Trit logical and, '&'")
    for (t in ta) for (tt in ta) println("  ${t.pad()} & ${tt.pad()} = ${t and tt}")

    println()
    println("Trit logical or, '|'")
    for (t in ta) for (tt in ta) println("  ${t.pad()} | ${tt.pad()} = ${t or tt}")

    println()
    println("Trit logical exclusive-or, '^'")
    for (t in ta) for (tt in ta) println("  ${t.pad()} ^ ${tt.pad()} = ${t xor tt}")
}
