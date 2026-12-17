// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_py.py (Rosetta Code has no C++ solution; the task is omitted for C++). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ (this toolchain) has no reflection (D73): MyClass keeps its own method table of pointers to member functions, built
// inside the class so that it can name the protected and private ones, and the program lists it sorted by name.
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

class MySuperClass {
public:
    void mySuperClassMethod() {}
};

class MyClass : public MySuperClass {
public:
    struct Entry { std::string name; std::string visibility; void (MyClass::*fn)(); };

    void myPublicMethod() {}
    void myInternalMethod() {}

    static std::vector<Entry> methods() {
        return {
            {"mySuperClassMethod", "public", &MyClass::mySuperClassMethod},
            {"myPublicMethod", "public", &MyClass::myPublicMethod},
            {"myInternalMethod", "public", &MyClass::myInternalMethod},
            {"myProtectedMethod", "protected", &MyClass::myProtectedMethod},
            {"myPrivateMethod", "private", &MyClass::myPrivateMethod},
        };
    }

protected:
    void myProtectedMethod() {}

private:
    void myPrivateMethod() {}
};

int main() {
    auto methods = MyClass::methods();
    std::sort(methods.begin(), methods.end(), [](const auto &a, const auto &b) { return a.name < b.name; });
    std::cout << "List of methods declared in MyClass and its superclasses:\n\n";
    for (const auto &m : methods) std::cout << m.name << ", " << m.visibility << "\n";
    return 0;
}
