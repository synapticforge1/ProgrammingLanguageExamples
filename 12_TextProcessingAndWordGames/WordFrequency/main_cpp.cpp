// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (UTF-8 words, ties in first-seen order). See ATTRIBUTION.md.
#include <algorithm>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <unordered_map>
#include <vector>

// Like Python's \w for this text: letters, digits and '_' (Latin-1 and Latin Extended-A letters, vulgar fractions).
static bool is_word(unsigned c) {
  if (c < 0x80) return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
  if (c == 0xAA || c == 0xB5 || c == 0xBA || c == 0xB2 || c == 0xB3 || c == 0xB9 || (c >= 0xBC && c <= 0xBE)) return true;
  return (c >= 0xC0 && c <= 0xFF && c != 0xD7 && c != 0xF7) || (c >= 0x100 && c <= 0x17F);
}

static unsigned lower(unsigned c) {
  if (c >= 'A' && c <= 'Z') return c + 32;
  if (c == 0x152) return 0x153;
  if (c >= 0xC0 && c <= 0xDE && c != 0xD7) return c + 32;
  return c;
}

static void append_utf8(std::string& s, unsigned c) {
  if (c < 0x80) {
    s.push_back((char)c);
  } else if (c < 0x800) {
    s.push_back((char)(0xC0 | (c >> 6)));
    s.push_back((char)(0x80 | (c & 0x3F)));
  } else {
    s.push_back((char)(0xE0 | (c >> 12)));
    s.push_back((char)(0x80 | ((c >> 6) & 0x3F)));
    s.push_back((char)(0x80 | (c & 0x3F)));
  }
}

struct Count { int count; int first; };

int main() {
  int head = 10;
  std::ifstream in("rsc/les_mis_135-0.txt", std::ios::binary);
  if (!in) return std::cerr << "file open failed\n", 1;
  std::string text{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};

  std::unordered_map<std::string, Count> counts;
  std::string word;
  auto flush = [&]() {
    if (word.empty()) return;
    int next = (int)counts.size();
    auto it = counts.try_emplace(word, Count{0, next}).first;
    ++it->second.count;
    word.clear();
  };
  size_t i = 0, n = text.size();
  while (i < n) {
    unsigned char lead = text[i++];
    unsigned c = lead;
    int extra = lead >= 0xF0 ? 3 : lead >= 0xE0 ? 2 : lead >= 0xC0 ? 1 : 0;
    if (extra) {
      c &= 0x3F >> extra;
      while (extra-- && i < n) c = (c << 6) | ((unsigned char)text[i++] & 0x3F);
    }
    if (is_word(c)) append_utf8(word, lower(c));
    else flush();
  }
  flush(); // if file ends w/o a separator

  std::vector<std::pair<const std::string, Count> const*> out;
  for (auto& count : counts) out.push_back(&count);
  std::sort(out.begin(), out.end(), [](auto const* a, auto const* b) {
    if (a->second.count != b->second.count) return a->second.count > b->second.count;
    return a->second.first < b->second.first;
  });
  if ((int)out.size() > head) out.resize(head);
  std::printf("%10s %6s\n", "WORD", "COUNT");
  for (auto const& count : out) {
    std::printf("%10s %6d\n", count->first.c_str(), count->second.count);
  }
  return 0;
}
