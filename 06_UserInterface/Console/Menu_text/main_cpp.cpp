// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

void print_menu(const std::vector<std::string>& terms)
{
    std::cout << "\n   M E N U\n\n";
    for (size_t i = 0; i < terms.size(); i++) {
        std::cout << i + 1 << ": " << terms[i] << '\n';
    }
}

int parse_entry(const std::string& entry, int max_number)
{
    int number = std::stoi(entry);
    if (number < 1 || number > max_number) {
        throw std::invalid_argument("");
    }

    return number;
}

std::string data_entry(const std::string& prompt, const std::vector<std::string>& terms)
{
    if (terms.empty()) {
        return "";
    }

    int choice;
    while (true) {
        print_menu(terms);
        std::cout << "\n" << prompt << " 1 - " << terms.size() << " : ";

        std::string entry;
        if (!std::getline(std::cin, entry)) {
            return "Exit";
        }

        try {
            choice = parse_entry(entry, terms.size());
            return terms[choice - 1];
        } catch (std::invalid_argument&) {
        } catch (std::out_of_range&) {
        }
    }
}

int main()
{
    std::vector<std::string> terms = {"fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit"};
    while (true) {
        std::string choice = data_entry("Enter your choice", terms);
        if (choice == "Exit") {
            std::cout << "\nGoodbye!" << std::endl;
            break;
        }
        std::cout << "\nYou chose : " << choice << std::endl;
    }
}
