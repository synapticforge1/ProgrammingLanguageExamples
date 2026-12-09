// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <vector>
#include <algorithm>
#include <string>
#include <iomanip>

template <typename T>
auto orderDisjointArrayItems(std::vector<T> M, std::vector<T> N) {
  std::vector<T*> M_p(std::size(M));
  for (auto i = 0; i < std::size(M_p); ++i) {
    M_p[i] = &M[i];
  }
  for (auto e : N) {
    auto i = std::find_if(std::begin(M_p), std::end(M_p), [e](auto c) -> bool {
      if (c != nullptr) {
        if (*c == e) return true;
      }
      return false;
    });
    if (i != std::end(M_p)) {
      *i = nullptr;
    }
  }
  for (auto i = 0; i < std::size(N); ++i) {
    auto j = std::find_if(std::begin(M_p), std::end(M_p), [](auto c) -> bool {
      return c == nullptr;
    });
    if (j != std::end(M_p)) {
      *j = &M[std::distance(std::begin(M_p), j)];
      **j = N[i];
    }
  }
  return M;
}

// whitespace-separated words if the text has a space, else single characters
static std::vector<std::string> toks(const std::string& s) {
  std::vector<std::string> r;
  if (s.find(' ') != std::string::npos) {
    size_t p = 0;
    while (p < s.size()) {
      size_t q = s.find(' ', p);
      if (q == std::string::npos) q = s.size();
      r.push_back(s.substr(p, q - p));
      p = q + 1;
    }
  } else {
    for (char c : s) r.push_back(std::string(1, c));
  }
  return r;
}

static std::string join(const std::vector<std::string>& v) {
  std::string s;
  for (size_t i = 0; i < v.size(); i++) s += (i ? " " : "") + v[i];
  return s;
}

int main() {
  const std::vector<std::pair<std::string, std::string>> cases = {
    {"the cat sat on the mat", "mat cat"}, {"the cat sat on the mat", "cat mat"},
    {"ABCABCABC", "CACA"}, {"ABCABDABE", "EADA"}, {"AB", "B"}, {"AB", "BA"}, {"ABBA", "BA"},
    {"", ""}, {"A", "A"}, {"AB", ""}, {"ABBA", "AB"}, {"ABAB", "AB"}, {"ABAB", "BABA"},
    {"ABCCBA", "ACAC"}, {"ABCCBA", "CACA"}};
  for (const auto& [ds, is] : cases) {
    auto M = toks(ds), N = toks(is);
    std::cout << "Data M: " << std::left << std::setw(24) << ("'" + join(M) + "'")
              << " Order N: " << std::setw(9) << ("'" + join(N) + "'");
    auto res = orderDisjointArrayItems<std::string>(M, N);
    std::cout << " -> M' '" << join(res) << "'" << std::endl;
  }
  return 0;
}
