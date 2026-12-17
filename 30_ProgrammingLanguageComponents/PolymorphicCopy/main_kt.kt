// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC open class with an overriding copy() is kept; T, S1 and S2 of the shared program replace Animal and Dog.
open class T {
    var myValue = "I'm a T."
    open fun name() = "T"
    open fun speak() = println(name() + " Hello " + myValue)
    open fun copy(): T { val t = T(); t.myValue = myValue; return t }
}

class S1 : T() {
    override fun name() = "S1"
    override fun speak() = println(name() + " Meow " + myValue)
    override fun copy(): T { val t = S1(); t.myValue = myValue; return t }
}

class S2 : T() {
    override fun name() = "S2"
    override fun speak() = println(name() + " Woof " + myValue)
    override fun copy(): T { val t = S2(); t.myValue = myValue; return t }
}

fun main(args: Array<String>) {
    println("creating initial objects of types S1, S2, and T")
    val a: T = S1()
    a.myValue = "Green"
    a.speak()

    val b: T = S2()
    b.myValue = "Blue"
    b.speak()

    var u: T = T()
    u.myValue = "Purple"
    u.speak()

    println("Making copy of a as u, colors and types should match")
    u = a.copy()  // calls S1.copy() because the runtime type of a is S1
    u.speak()
    a.speak()
    println("Assigning new color to u, A's color should be unchanged.")
    u.myValue = "Orange"
    u.speak()
    a.speak()

    println("Assigning u to reference same object as b, colors and types should match")
    u = b
    u.speak()
    b.speak()
    println("Assigning new color to u. Since u,b references same object b's color changes as well")
    u.myValue = "Yellow"
    u.speak()
    b.speak()
}
