// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no C++ solution; the task is omitted for C++). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ has no reflection (D73), so the program reads its own source file, main_cpp.cpp, finds the definition of
// some_func and prints its name, file, line and source text.
#include <fstream>
#include <iostream>
#include <string>

void some_func() {
    std::cout << "some_func called\n";
}

int main() {
    std::ifstream in("main_cpp.cpp");
    std::string text;
    int n = 0;
    bool found = false;
    while (std::getline(in, text)) {
        n++;
        if (!found && text.rfind("void some_func(", 0) == 0) {
            found = true;
            std::cout << "Name of function : some_func\nName of file     : main_cpp.cpp\nLine number      : " << n
                      << "\nSource           :\n";
        }
        if (found) {
            std::cout << text << "\n";
            if (text[0] == '}') break;
        }
    }
}
