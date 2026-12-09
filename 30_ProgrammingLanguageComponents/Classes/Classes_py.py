#base code
class MyClass:
    name2 = 2 # Class attribute

    def __init__(self):
        """
        Constructor  (Technically an initializer rather than a true "constructor")
        """
        self.name1 = 0 # Instance attribute
  
    def someMethod(self):
        """
        Method
        """
        self.name1 = 1
        MyClass.name2 = 3
  
  
myclass = MyClass() # class name, invoked as a function is the constructor syntax.

class MyOtherClass:
    count = 0  # Population of "MyOtherClass" objects
    def __init__(self, name, gender="Male", age=None):
        """
        One initializer required, others are optional (with different defaults)
        """
        MyOtherClass.count += 1
        self.name = name
        self.gender = gender
        if age is not None:
            self.age = age
        else: self.age = "-"
    def __del__(self):
        MyOtherClass.count -= 1

person1 = MyOtherClass("John")
print("Name: ",person1.name, "\tGender: ",person1.gender,"Age: ",person1.age)  # "Name: John    Gender: Male    Age: -"
print()
person2 = MyOtherClass("Jane", "Female", 23)
print("Name: ",person2.name, "\tGender:",person2.gender, "\tAge: ",person2.age)  # "Name: Jane  Gender: Female  Age: 23"