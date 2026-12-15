// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (words are split on single spaces, so the double space after a period is kept, as in Python's textwrap). See ATTRIBUTION.md.
#include <iostream>
#include <sstream>
#include <string>

const char *text =
{
    "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, "
    "and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are "
    "expanded and other whitespace characters converted to space.  See TextWrapper class for "
    "available keyword args to customize wrapping behaviour."
};

std::string wrap(const char *text, size_t line_length = 72)
{
    std::istringstream words(text);
    std::ostringstream wrapped;
    std::string word;

    if (std::getline(words, word, ' ')) {
        wrapped << word;
        size_t space_left = line_length - word.length();
        while (std::getline(words, word, ' ')) {
            if (space_left < word.length() + 1) {
                wrapped << '\n' << word;
                space_left = line_length - word.length();
            } else {
                wrapped << ' ' << word;
                space_left -= word.length() + 1;
            }
        }
    }
    return wrapped.str();
}

int main()
{
    std::cout << wrap(text, 75) << "\n\n";
    std::cout << wrap(text, 45) << "\n\n";
    std::cout << wrap(text, 85) << "\n";
}
