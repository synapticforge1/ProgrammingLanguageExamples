// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <vector>

// Decode a UTF-8 string into code points.
std::u32string decode(const std::string& s) {
   std::u32string out;
   for (std::size_t i = 0; i < s.size();) {
      unsigned char c = s[i];
      int extra = c < 0x80 ? 0 : c < 0xE0 ? 1 : c < 0xF0 ? 2 : 3;
      char32_t v = extra == 0 ? c : c & (0x3F >> extra);
      for (int k = 1; k <= extra; ++k) v = (v << 6) | (s[i + k] & 0x3F);
      i += extra + 1;
      out.push_back(v);
   }
   return out;
}

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
std::vector<int> wordle(const std::u32string& answer, const std::u32string& guess) {
   const std::size_t n = guess.length();
   std::u32string answerCopy = answer;
   std::vector<int> result(n, 0);
   for (std::size_t i = 0; i < n; ++i) {
      if (answer[i] == guess[i]) {
         answerCopy[i] = 0;
         result[i] = 2;
      }
   }
   for (std::size_t i = 0; i < n; ++i) {
      if (result[i] == 2) continue;
      std::size_t index = answerCopy.find(guess[i]);
      if (index != std::u32string::npos) {
         answerCopy[index] = 0;
         result[i] = 1;
      }
   }
   return result;
}

int main() {
   const char* names[] = { "gray", "amber", "green" };
   const std::vector<std::pair<std::string, std::string>> pairs = {
      {"ALLOW", "LOLLY"}, {"CHANT", "LATTE"}, {"ROBIN", "ALERT"},
      {"ROBIN", "SONIC"}, {"ROBIN", "ROBIN"}, {"BULLY", "LOLLY"},
      {"ADAPT", "SÅLÅD"}, {"Ukraine", "Ukraíne"}, {"BBAAB", "BBBBBAA"},
      {"BBAABBB", "AABBBAA"} };

   std::cout << "Target -> Guess -> Scores\n\n";
   for (const auto& [target, guess] : pairs) {
      std::u32string a = decode(target), g = decode(guess);
      if (a.length() != 5) {
         std::cout << target << ": Expected 5 character target.\n";
      } else if (g.length() != 5) {
         std::cout << guess << ": Expected 5 character guess.\n";
      } else {
         std::vector<int> res = wordle(a, g);
         std::cout << target << " -> " << guess << " -> [";
         for (std::size_t i = 0; i < res.size(); ++i) std::cout << (i ? ", " : "") << res[i];
         std::cout << "] ->";
         for (int r : res) std::cout << ' ' << names[r];
         std::cout << '\n';
      }
   }
}
