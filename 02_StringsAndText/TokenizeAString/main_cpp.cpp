// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <string>
#include <sstream>
#include <vector>
#include <iterator>
#include <iostream>
#include <algorithm>
int main()
{
    std::string s = "Hello,How,Are,You,Today";
    std::vector<std::string> v;
    std::istringstream buf(s);
    for(std::string token; getline(buf, token, ','); )
        v.push_back(token);
    for(std::size_t i = 0; i < v.size(); ++i)
        std::cout << (i ? "." : "") << v[i];
    std::cout << '\n';
}
