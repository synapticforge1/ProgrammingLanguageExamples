# Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass:
    @staticmethod
    def staticMethod(s):
        print(s)

    def instanceMethod(self, s):
        print(s)

if __name__ == "__main__":
    mc = MyClass()
    mc.instanceMethod("Hello instance world!")
    MyClass.staticMethod("Hello static world!")
