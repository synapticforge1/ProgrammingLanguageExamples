// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>

class MyClass {
public:
    void instanceMethod(const std::string &s) { std::cout << s << "\n"; }
    static void staticMethod(const std::string &s) { std::cout << s << "\n"; }
};

int main() {
    MyClass myInstance;
    // Instance
    myInstance.instanceMethod("Hello instance world!");
    // Static
    MyClass::staticMethod("Hello static world!");
}
