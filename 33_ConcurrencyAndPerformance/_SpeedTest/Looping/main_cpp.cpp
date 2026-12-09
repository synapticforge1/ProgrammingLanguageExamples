// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
#include <chrono>
#include <iostream>
#include <string>

int main() {
    auto start = std::chrono::steady_clock::now();

    // Pre-reserved std::string; 1,000,000 numbers need 6,888,896 characters.
    std::string output;
    output.reserve(8000000);
    for (int i = 1; i <= 1000000; i++) {
        output += std::to_string(i);
        output += ' ';
    }

    std::chrono::duration<double, std::milli> ms = std::chrono::steady_clock::now() - start;
    std::cerr << ms.count() << " milli-s\n";

    // The string itself is not printed (about 6.9 MB); a summary read back from it is.
    long count = 0;
    for (char c : output) {
        if (c == ' ') count++;
    }
    std::size_t end = output.size() - 1;  // the trailing space
    std::size_t first = output.rfind(' ', end - 1);
    first = (first == std::string::npos) ? 0 : first + 1;
    std::cout << "Built a string of " << count << " numbers: " << output.size() << " characters\n";
    std::cout << "Last number: " << output.substr(first, end - first) << "\n";
    return 0;
}
