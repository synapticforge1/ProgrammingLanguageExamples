// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with the Python task's four x lookups added; Kotlin cannot name a top-level value that a local hides, so scoped_global calls a top-level function. See ATTRIBUTION.md.
class SomeClass {
    val id: Int

    companion object {
        private var lastId = 0
        val objectsCreated get() = lastId
    }

    init {
        id = ++lastId
    }
}

val x = "From global scope"

fun globalX() = x

fun outerfunc() {
    val x = "From scope at outerfunc"

    fun scopedLocal(): String {
        val x = "scope local"
        return "scoped_local scope gives x = " + x
    }
    println(scopedLocal())

    fun scopedNonlocal() = "scoped_nonlocal scope gives x = " + x
    println(scopedNonlocal())

    fun scopedGlobal() = "scoped_global scope gives x = " + globalX()
    println(scopedGlobal())

    fun scopedNotdefinedlocally() = "scoped_notdefinedlocally scope gives x = " + x
    println(scopedNotdefinedlocally())
}

fun main(args: Array<String>) {
    // RC example: a companion's private counter, visible only inside SomeClass
    val sc1 = SomeClass()
    val sc2 = SomeClass()
    check(sc1.id == 1 && sc2.id == 2 && SomeClass.objectsCreated == 2)
    outerfunc()
}
