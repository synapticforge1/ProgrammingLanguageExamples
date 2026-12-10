// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <array>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

// A multiset specialized for strings consisting of lowercase
// letters ('a' to 'z').
class letterset {
public:
    letterset() {
        count_.fill(0);
    }
    explicit letterset(const std::string& str) {
        count_.fill(0);
        for (char c : str)
            add(c);
    }
    bool contains(const letterset& set) const {
        for (size_t i = 0; i < count_.size(); ++i) {
            if (set.count_[i] > count_[i])
                return false;
        }
        return true;
    }
    unsigned int count(char c) const {
        return count_[index(c)];
    }
    bool is_valid() const {
        return count_[0] == 0;
    }
    void add(char c) {
        ++count_[index(c)];
    }
private:
    static bool is_letter(char c) { return c >= 'a' && c <= 'z'; }
    static int index(char c) { return is_letter(c) ? c - 'a' + 1 : 0; }
    // elements 1..26 contain the number of times each lowercase
    // letter occurs in the word
    // element 0 is the number of other characters in the word
    std::array<unsigned int, 27> count_;
};

using dictionary = std::vector<std::pair<std::string, letterset>>;

dictionary load_dictionary(const std::string& filename, size_t min_length,
                           size_t max_length) {
    std::ifstream in(filename);
    if (!in)
        throw std::runtime_error("Cannot open file " + filename);
    std::string word;
    dictionary result;
    while (getline(in, word)) {
        while (!word.empty() && (word.back() == '\r' || word.back() == ' '))
            word.pop_back();
        if (word.size() < min_length)
            continue;
        if (word.size() > max_length)
            continue;
        letterset set(word);
        if (set.is_valid())
            result.emplace_back(word, set);
    }
    return result;
}

void word_wheel(const dictionary& dict, const std::string& letters,
                char central_letter) {
    letterset set(letters);
    std::vector<std::string> words;
    for (const auto& pair : dict) {
        const auto& word = pair.first;
        const auto& subset = pair.second;
        if (subset.count(central_letter) > 0 && set.contains(subset))
            words.push_back(word);
    }
    std::cout << "Found " << words.size() << " words:\n";
    for (const auto& w : words)
        std::cout << w << '\n';
}

int main() {
    try {
        auto dict = load_dictionary("rsc/unixdict.txt", 3, 9);
        std::string letters = "ndeokgelw";
        word_wheel(dict, letters, letters[4]);
    } catch (const std::exception& ex) {
        std::cerr << ex.what() << '\n';
        return 1;
    }
    return 0;
}
