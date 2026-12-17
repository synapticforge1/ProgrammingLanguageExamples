// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class MyClass : Object {
    // Instance variable
    public int variable;

    // Method
    public void some_method() {
        variable = 24;
    }

    // Constructor
    public MyClass() {
        variable = 42;
    }
}

// The shared second class: a population counter, a name, a gender and an age.
public class MyOtherClass : Object {
    public static int count = 0;  // Population of MyOtherClass objects
    public string name;
    public string gender;
    public string age;

    public MyOtherClass(string name, string gender = "Male", string age = "-") {
        count++;
        this.name = name;
        this.gender = gender;
        this.age = age;
    }
}

void main() {
    // Class instance
    MyClass instance = new MyClass();
    instance.some_method();
    instance.variable = 84;

    MyOtherClass person1 = new MyOtherClass("John");
    print("Name: %s\tGender: %s\tAge: %s\n", person1.name, person1.gender, person1.age);
    print("\n");

    MyOtherClass person2 = new MyOtherClass("Jane", "Female", "23");
    print("Name: %s\tGender: %s\tAge: %s\n", person2.name, person2.gender, person2.age);
}
