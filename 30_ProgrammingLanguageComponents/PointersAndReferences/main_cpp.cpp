// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <cstddef>
#include <iostream>
#include <string>

struct Cell { int value; };

static void foo(const std::string &s) { std::cout << s << "\n"; }

int main() {
    Cell *d = new Cell{10};
    std::cout << d->value << "\n";
    delete d;

    void (*b[1])(const std::string &) = {foo}; // a function pointer in an array
    b[0]("foo");

    int var = 3;
    int *pointer = &var;
    int &ref = var;
    std::cout << "var = " << var << ", *pointer = " << *pointer << "\n";
    ref = 42; // sets var to 42
    std::cout << "after *pointer = 42: var = " << var << "\n";
    int other = 7;
    pointer = &other;
    std::cout << "pointer rebound to other: *pointer = " << *pointer << "\n";

    int array[4] = {1, 2, 3, 7};
    int &ref3 = array[0];
    std::cout << "element 4 through an array pointer: " << (&ref3)[3] << "\n";

    Cell x{0};
    Cell &alias = x;
    x.value = 5;
    std::cout << "alias of an object sees the change: " << alias.value << "\n";

    int arr[3] = {1, 2, 3};
    int(&same)[3] = arr;
    arr[0] = 99;
    int copy[3] = {arr[0], arr[1], arr[2]};
    arr[1] = 77;
    std::cout << "arr = " << arr[0] << " " << arr[1] << " " << arr[2] << ", alias = " << same[0] << " "
              << same[1] << " " << same[2] << ", copy = " << copy[0] << " " << copy[1] << " " << copy[2] << "\n";

    pointer = nullptr;
    std::cout << "pointer is null: " << (pointer == nullptr ? "true" : "false") << "\n";
    return 0;
}
