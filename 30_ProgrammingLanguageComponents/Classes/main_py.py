# Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass:
    name2 = 2  # Class attribute

    def __init__(self):
        self.name1 = 0  # Instance attribute

    def some_method(self):
        self.name1 = 1
        MyClass.name2 = 3


class MyOtherClass:
    count = 0  # Population of "MyOtherClass" objects

    def __init__(self, name, gender=None, age=None):
        MyOtherClass.count += 1
        self.name = name
        self.gender = gender if gender is not None else "Male"
        self.age = str(age) if age is not None else "-"

    def cleanup(self):
        MyOtherClass.count -= 1


if __name__ == "__main__":
    myclass = MyClass()  # class name, invoked as a constructor

    person1 = MyOtherClass("John")
    print(f"Name: {person1.name}\tGender: {person1.gender}\tAge: {person1.age}")
    print()

    person2 = MyOtherClass("Jane", "Female", 23)
    print(f"Name: {person2.name}\tGender: {person2.gender}\tAge: {person2.age}")

