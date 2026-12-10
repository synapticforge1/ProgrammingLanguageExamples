// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for the shared subset order (ordered vectors instead of std::set). See ATTRIBUTION.md.
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

template <class S>
auto powerset(const S& s)
{
    std::vector<S> ret;
    ret.emplace_back();
    for (auto&& e: s) {
        std::cout << "r: " << std::left << std::setw(55);
        std::string text = "[";
        for (size_t i = 0; i < ret.size(); i++) {
            text += i ? ", [" : "[";
            for (size_t j = 0; j < ret[i].size(); j++)
                text += (j ? ", " : "") + std::to_string(ret[i][j]);
            text += "]";
        }
        std::cout << text + "]" << " e: " << e << "\n";
        std::vector<S> rs;
        for (auto x: ret) {
            x.push_back(e);
            rs.push_back(x);
        }
        ret.insert(end(ret), begin(rs), end(rs));
    }
    return ret;
}

int main()
{
    std::vector<int> s = {0, 1, 2, 3};
    auto pset = powerset(s);

    std::cout << "\npowersetlist([0, 1, 2, 3]) =\n  [";
    const char* sep = "";
    for (auto&& subset: pset) {
        std::cout << sep << "[";
        const char* prefix = "";
        for (auto&& e: subset) {
            std::cout << prefix << e;
            prefix = ", ";
        }
        std::cout << "]";
        sep = ", ";
    }
    std::cout << "]\n";
}
