# Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Python has no private or protected methods: the visibility shown is the underscore naming convention.
import inspect

class MySuperClass:
    def mySuperClassMethod(self):
        pass

class MyClass(MySuperClass):
    def myPublicMethod(self):
        pass

    def myInternalMethod(self):
        pass

    def myProtectedMethod(self):
        pass

    def myPrivateMethod(self):
        pass

if __name__ == "__main__":
    c = MyClass
    print(f"List of methods declared in {c.__name__} and its superclasses:\n")
    
    methods = inspect.getmembers(c, predicate=inspect.isfunction)
    for name, method in methods:
        visibility = "public"
        if name.startswith("_"):
            if name.startswith("__"):
                visibility = "private"
            else:
                visibility = "protected"
        print(f"{name}, {visibility}")
