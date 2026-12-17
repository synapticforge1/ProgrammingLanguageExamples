// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

struct MyClass
{
    int variable;
}

fn MyClass new_my_class() => { .variable = 0 };

fn void MyClass.some_method(&self)
{
    self.variable = 1;
}

// The shared second class: a population counter, a name, a gender and an age.
int my_other_class_count = 0; // Population of MyOtherClass objects

struct MyOtherClass
{
    String name;
    String gender;
    String age;
}

fn MyOtherClass new_my_other_class(String name, String gender = "Male", String age = "-")
{
    my_other_class_count++;
    return { .name = name, .gender = gender, .age = age };
}

fn void main()
{
    MyClass obj = new_my_class();
    obj.some_method();

    MyOtherClass person1 = new_my_other_class("John");
    io::printfn("Name: %s\tGender: %s\tAge: %s", person1.name, person1.gender, person1.age);
    io::printn("");

    MyOtherClass person2 = new_my_other_class("Jane", "Female", "23");
    io::printfn("Name: %s\tGender: %s\tAge: %s", person2.name, person2.gender, person2.age);
}
