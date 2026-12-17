// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution is a set of call forms without definitions; the shared functions are defined here.
// C++ has no named arguments: a struct with default member values stands in for them.
#include <cmath>
#include <functional>
#include <iostream>
#include <string>

void fun1() { std::cout << "No arguments\n"; }

void fun2(int i) { std::cout << "One argument = " << i << "\n"; }

void fun3(int i, int j = 0) {
    std::cout << "One required argument = " << i << ", one optional argument = " << j << "\n";
}

template <typename... Args>
void fun4(Args... v) {
    std::cout << "Variable number of arguments = [";
    const char *sep = "";
    ((std::cout << sep << v, sep = ", "), ...);
    std::cout << "]\n";
}

int fun5(int i) { return i * i; }

int fun6(int i, std::function<int(int)> f) { return f(i); }

double fun7(int i) { return i / 2.0; }

auto fun8(std::string x) { return [x](std::string y) { return x + " " + y; }; }

// RC: passing by reference
void f(int &y) { y++; }

int main() {
    fun1();                       // no arguments
    fun2(2);                      // fixed number of arguments, one here
    fun3(3);                      // optional argument, default value used here
    fun4(4, 5, 6);                // variable number of arguments
    fun3(7, 8);                   // no named arguments in C++
    bool b = false;
    if (b) fun1(); else fun2(9);  // statement context
    std::cout << 1 + fun6(4, fun5) + 3 << "\n";  // first class context within an expression
    std::cout << fun5(5) << "\n"; // obtaining return value
    std::cout << std::round(2.6) << "\n";        // built-in function
    fun1();                       // subroutine (void)
    std::cout << fun7(11) << "\n";
    std::cout << fun8("Hello")("world") << "\n";  // partial application by closure
    int x = 0;
    f(x);                         // by reference (RC); prints nothing
    return 0;
}
