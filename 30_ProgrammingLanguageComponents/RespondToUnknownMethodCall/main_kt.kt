// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for the shared test data. Its __noSuchMethod__ hook exists only in Kotlin/JS with dynamic; Kotlin/JVM has no such feature, so call() looks the method up by name and passes an unknown one to __noSuchMethod__. See ATTRIBUTION.md.
class C {
    fun foo() = println("this is foo")
    fun bar() = println("this is bar")

    // the hook that responds to a method this class does not have
    fun __noSuchMethod__(id: String, args: Array<Any>) {
        println("tried to handle unknown method $id")
        if (args.size > 0) println("it had arguments: ('${args.joinToString("', '")}'${if (args.size == 1) "," else ""})")
    }

    // stands in for Kotlin/JS's dynamic call
    fun call(id: String, vararg args: Any) {
        val m = C::class.java.methods.firstOrNull { it.name == id && it.parameterCount == args.size && it.declaringClass == C::class.java }
        if (m != null) m.invoke(this, *args) else __noSuchMethod__(id, arrayOf(*args))
    }
}

fun main(args: Array<String>) {
    val c = C()
    c.call("foo")
    c.call("bar")
    c.call("grill")
    c.call("ding", "dong")
}
