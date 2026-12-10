// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <cctype>
#include <fstream>
#include <iostream>
#include <string>
#include <unordered_map>
#include <vector>

struct Textonym_Checker {
private:
    int total;
    int elements;
    int textonyms;
    int max_found;
    std::vector<std::string> max_strings;
    std::unordered_map<std::string, std::vector<std::string>> values;

    int get_mapping(std::string &result, const std::string &input)
    {
        static std::unordered_map<char, char> mapping = {
            {'A', '2'}, {'B', '2'}, {'C', '2'},
            {'D', '3'}, {'E', '3'}, {'F', '3'},
            {'G', '4'}, {'H', '4'}, {'I', '4'},
            {'J', '5'}, {'K', '5'}, {'L', '5'},
            {'M', '6'}, {'N', '6'}, {'O', '6'},
            {'P', '7'}, {'Q', '7'}, {'R', '7'}, {'S', '7'},
            {'T', '8'}, {'U', '8'}, {'V', '8'},
            {'W', '9'}, {'X', '9'}, {'Y', '9'}, {'Z', '9'}
        };

        result = input;
        for (char &c : result) {
            if (!isalpha((unsigned char)c)) return 0;
            c = mapping[toupper((unsigned char)c)];
        }

        return 1;
    }

public:
    Textonym_Checker() : total(0), elements(0), textonyms(0), max_found(0) { }

    ~Textonym_Checker() { }

    void add(const std::string &str) {
        std::string mapping;
        total++;

        if (!get_mapping(mapping, str)) return;

        const int num_strings = values[mapping].size();

        if (num_strings == 1) textonyms++;
        elements++;

        if (num_strings > max_found) {
            max_strings.clear();
            max_strings.push_back(mapping);
            max_found = num_strings;
        }
        else if (num_strings == max_found)
            max_strings.push_back(mapping);

        values[mapping].push_back(str);
    }

    static std::string join(const std::vector<std::string> &v) {
        std::string s;
        for (size_t i = 0; i < v.size(); i++) {
            if (i > 0) s += ", ";
            s += v[i];
        }
        return s;
    }

    void results(const std::string &filename) {
        std::cout << "Read " << total << " words from '" << filename << "'\n\n";

        std::cout << "There are " << elements << " words in " << filename;
        std::cout << " which can be represented by the Textonyms mapping.\n";
        std::cout << "They require " << values.size() <<
                     " digit combinations to represent them.\n";
        std::cout << textonyms << " digit combinations represent Textonyms.\n\n";
        std::cout << "The numbers mapping to the most words map to ";
        std::cout << max_found + 1 << " words each:\n";

        std::sort(max_strings.begin(), max_strings.end());
        for (auto &it1 : max_strings)
            std::cout << "  " << it1 << " maps to: " << join(values[it1]) << '\n';
    }

    // the interactive part: one scripted move
    bool move(const std::string &inp) {
        std::cout << "\nType a number or a word to get the translation and textonyms: " << inp << '\n';
        if (inp.empty()) {
            std::cout << "Thank you\n";
            return false;
        }
        if (inp.find_first_not_of("23456789") == std::string::npos) {
            auto match = values.find(inp);
            if (match == values.end())
                std::cout << "  Number " << inp << " has no textonyms in the dictionary.\n";
            else
                std::cout << "  Number " << inp << " has the following textonyms in the dictionary: "
                          << join(match->second) << '\n';
            return true;
        }
        std::string num;
        if (get_mapping(num, inp)) {
            auto &list = values[num];
            bool in_dict = std::find(list.begin(), list.end(), inp) != list.end();
            std::cout << "  Word " << inp << " is" << (in_dict ? "" : "n't")
                      << " in the dictionary and is number " << num
                      << " with textonyms: " << join(list) << '\n';
        } else {
            std::cout << "  I don't understand '" << inp << "'\n";
        }
        return true;
    }
};

int main()
{
    auto filename = "rsc/unixdict.txt";
    std::ifstream input(filename);
    Textonym_Checker tc;

    if (input.is_open()) {
        std::string word;
        while (input >> word) {
            std::transform(word.begin(), word.end(), word.begin(),
                           [](unsigned char c) { return std::tolower(c); });
            tc.add(word);
        }
    }

    input.close();

    tc.results(filename);
    for (const char *inp : {"269", "paw", "home", "12", "9999999999", ""})
        if (!tc.move(inp)) break;
}
