// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class MyClass(val myInt: Int) {
   fun treble(): Int = myInt * 3
}

// The shared second class: a population counter, a name, a gender and an age.
class MyOtherClass(val name: String, val gender: String = "Male", val age: String = "-") {
    init {
        count += 1
    }

    companion object {
        var count: Int = 0  // Population of MyOtherClass objects
    }
}

fun main() {
    val mc = MyClass(24)
    check(mc.treble() == 72)

    val person1 = MyOtherClass("John")
    println("Name: ${person1.name}\tGender: ${person1.gender}\tAge: ${person1.age}")
    println()

    val person2 = MyOtherClass("Jane", "Female", "23")
    println("Name: ${person2.name}\tGender: ${person2.gender}\tAge: ${person2.age}")
}
