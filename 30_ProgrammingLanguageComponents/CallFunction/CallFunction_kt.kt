fun noArgs() {}

fun main() {
    noArgs()
    fixedArgs(1, 2)
    fixedArgs(y = 2, x = 1)

    val myargs = arrayOf(1, 2)
    fixedArgs(*myargs)
    optArgs()
    optArgs(3.141)
    varArgs(1, 2, 3)
    varArgs(1, 2 to 3)
    varArgs()

    fixedArgs(y = 2, x = 1)

    if (true) {
        noArgs()
    }

    assert(noArgs() == null)
    val x = returnSomething()
    isBuiltin(::pow)
    isBuiltin(::isBuiltin)

    takesAnything(1, 2, 3, key1 = "value1", key2 = "value2")
}

fun fixedArgs(x: Int, y: Int) {
    println("x=$x, y=$y")
}

fun optArgs(x: Int = 1) {
    println(x)
}

fun varArgs(vararg v: Any) {
    println(v.contentToString())
}

fun returnSomething(): Int {
    return 1
}

fun isBuiltin(x: KFunction<*>) {
    println(x.name in builtIns)
}

val builtIns = setOf(
    "equals", "hashCode", "toString", "pair", "triple", "listOf", "mapOf", "setOf", "sequenceOf", // etc...
    // Add all the built-in function names you want to check against
)

fun takesAnything(vararg args: Any, kwargs: Map<String, Any>) {
    args.forEach { println(it) }
    kwargs.toSortedMap().forEach { (key, value) -> println("$key:$value") }

    // wrappedFn(*args, **kwargs) // This line is not valid Kotlin and needs clarification on what wrappedFn refers to
}


