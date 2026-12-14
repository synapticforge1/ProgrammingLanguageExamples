// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (a vector of pairs keeps insertion order; std::map would sort the keys). See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <utility>
#include <vector>

int main() {
    std::vector<std::pair<std::string, int>> myDict;
    myDict.push_back({"hello", 13});
    myDict.push_back({"world", 31});
    myDict.push_back({"!", 71});

    // iterating over key-value pairs:
    for (std::vector<std::pair<std::string, int>>::iterator it = myDict.begin(); it != myDict.end(); ++it) {
        const std::string& key = it->first;
        int& value = it->second;
        std::cout << "key = " << key << ", value = " << value << std::endl;
    }

    // iterating over keys (twice, as the Python version does):
    for (auto& kv : myDict)
        std::cout << "key = " << kv.first << std::endl;
    for (auto& kv : myDict)
        std::cout << "key = " << kv.first << std::endl;

    // iterating over values:
    for (auto& kv : myDict)
        std::cout << "value = " << kv.second << std::endl;

    return 0;
}
