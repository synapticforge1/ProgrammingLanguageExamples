// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <forward_list>
#include <string>

int main()
{
    std::forward_list<std::string> list{"big", "fjords", "vex", "quick", "waltz", "nymph"};
    bool first = true;
    for (const std::string& e : list) {
        if (!first)
            std::cout << " -> ";
        std::cout << e;
        first = false;
    }
    std::cout << std::endl;
}
