// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <fstream>
#include <string>
#include <map>
#include <vector>
#include <algorithm>

int main() {
  std::ifstream in("rsc/unixdict.txt");
  typedef  std::map<std::string, std::vector<std::string> > AnagramMap;
  AnagramMap anagrams;
  std::vector<std::string> order;   // keys in first-seen order, so the output is deterministic

  std::string word;
  size_t count = 0;
  while (std::getline(in, word)) {
    if (!word.empty() && word.back() == '\r') word.pop_back();
    std::string key = word;
    std::sort(key.begin(), key.end());
    // note: the [] op. automatically inserts a new value if key does not exist
    AnagramMap::mapped_type & v = anagrams[key];
    if (v.empty()) order.push_back(key);
    v.push_back(word);
    count = std::max(count, v.size());
  }

  in.close();

  for (const std::string & key : order) {
    const std::vector<std::string> & v = anagrams[key];
    if (v.size() >= count) {
      std::cout << "[";
      for (size_t i = 0; i < v.size(); i++)
        std::cout << (i ? ", " : "") << "'" << v[i] << "'";
      std::cout << "]" << std::endl;
    }
  }
  return 0;
}
