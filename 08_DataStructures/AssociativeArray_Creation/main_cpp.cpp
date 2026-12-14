// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <map>
#include <string>
#include <vector>

struct Triple { int gold, silver, bronze; };

int main() {
    // Create the map.
    std::map<std::string, Triple> olympicMedals;

    // Assign values with the operator[] and insert forms from the task page.
    olympicMedals["United States"] = {1072, 859, 749};
    olympicMedals["Soviet Union"] = {473, 376, 355};
    olympicMedals.insert(std::make_pair(std::string("Great Britain"), Triple{246, 276, 284}));
    olympicMedals.insert(std::pair<std::string, Triple>("Germany", {252, 260, 270}));

    // A std::map iterates in key order, so print in the insertion order explicitly.
    std::vector<std::string> order = {"United States", "Soviet Union", "Great Britain", "Germany"};
    for (const auto &country : order) {
        std::map<std::string, Triple>::iterator it = olympicMedals.find(country);
        if (it != olympicMedals.end()) {
            std::cout << country << ": Triple(gold=" << it->second.gold << ", silver=" << it->second.silver
                      << ", bronze=" << it->second.bronze << ")\n";
        }
    }
    return 0;
}
