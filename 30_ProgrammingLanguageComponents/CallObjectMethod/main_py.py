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