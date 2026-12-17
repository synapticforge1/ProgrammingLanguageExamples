// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

class MyClass {
    //constructor (not necessary if empty)
    this() {}

    void someMethod() {
        variable = 1;
    }

    // getter method
    @property int variable() const {
        return variable_;
    }

    // setter method
    @property int variable(int newVariable) {
        return variable_ = newVariable;
    }

    private int variable_;
}

// The shared second class: a population counter, a name, a gender and an age.
class MyOtherClass {
    static int count;  // Population of MyOtherClass objects
    string name, gender, age;

    this(string name, string gender = "Male", string age = "-") {
        count++;
        this.name = name;
        this.gender = gender;
        this.age = age;
    }
}

void main() {
    // On default class instances are allocated on the heap
    auto obj = new MyClass();
    obj.someMethod();
    obj.variable = 99;

    auto person1 = new MyOtherClass("John");
    writefln("Name: %s\tGender: %s\tAge: %s", person1.name, person1.gender, person1.age);
    writeln();

    auto person2 = new MyOtherClass("Jane", "Female", "23");
    writefln("Name: %s\tGender: %s\tAge: %s", person2.name, person2.gender, person2.age);
}
