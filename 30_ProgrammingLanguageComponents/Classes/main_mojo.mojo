# Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note (D73): Mojo 1.2 structs have no class (static) attributes and no global var, so the Python class attributes
# MyClass.name2 and MyOtherClass.count become a small Registry value that the program passes to the constructors.


struct Registry(Copyable, Movable):
    var name2: Int  # stands in for MyClass.name2
    var count: Int  # stands in for MyOtherClass.count

    def __init__(out self):
        self.name2 = 2
        self.count = 0


struct MyClass:
    var name1: Int  # Instance attribute

    def __init__(out self):  # the struct name, invoked as a constructor
        self.name1 = 0

    def some_method(mut self, mut reg: Registry):
        self.name1 = 1
        reg.name2 = 3


struct MyOtherClass:
    var name: String
    var gender: String
    var age: String

    def __init__(out self, mut reg: Registry, name: String, gender: String = "Male", age: Int = -1):
        reg.count += 1
        self.name = name
        self.gender = gender
        self.age = String(age) if age >= 0 else String("-")

    def cleanup(self, mut reg: Registry):
        reg.count -= 1


def main() raises:
    var reg = Registry()
    var myclass = MyClass()
    myclass.some_method(reg)

    var person1 = MyOtherClass(reg, "John")
    print("Name: " + person1.name + "\tGender: " + person1.gender + "\tAge: " + person1.age)
    print()

    var person2 = MyOtherClass(reg, "Jane", "Female", 23)
    print("Name: " + person2.name + "\tGender: " + person2.gender + "\tAge: " + person2.age)
