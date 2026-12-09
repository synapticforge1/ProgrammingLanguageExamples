class MyClass {
    var name1: Int = 0

    companion object {
        var name2: Int = 2
    }

    fun someMethod() {
        name1 = 1
        MyClass.name2 = 3
    }
}

val myclass = MyClass()

class MyOtherClass(val name: String, val gender: String = "Male", val age: String = "-") {
    init {
        count += 1
    }

    companion object {
        var count: Int = 0
    }

    protected fun finalize() {
        count -= 1
    }
}

val person1 = MyOtherClass("John")
println("Name: ${person1.name}\tGender: ${person1.gender}\tAge: ${person1.age}")

val person2 = MyOtherClass("Jane", "Female", "23")
println("Name: ${person2.name}\tGender: ${person2.gender}\tAge: ${person2.age}")