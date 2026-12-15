// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <string_view>
#include <string>
#include <iostream>

constexpr std::string_view spaces{ " \t\n\v\f\r" };

constexpr std::string_view trim_start(std::string_view str) {
	if (auto beg = str.find_first_not_of(spaces); beg != str.npos) {
		return str.substr(beg);
	}

	return str.substr(str.size());
}

constexpr std::string_view trim_end(std::string_view str) {
	if (auto end = str.find_last_not_of(spaces); end != str.npos) {
		return str.substr(0, end + 1);
	}

	return str.substr(0, 0);
}

constexpr std::string_view trim(std::string_view str) {
	auto beg = str.find_first_not_of(spaces);
	if (beg == str.npos) {
		return str.substr(str.size());
	}
	auto end = str.find_last_not_of(spaces);

	return str.substr(beg, end - beg + 1);
}

void show(std::string_view s) {
	std::string out;
	for (char c : s) {
		if (c == '\t') out += "\\t";
		else if (c == '\r') out += "\\r";
		else if (c == '\n') out += "\\n";
		else out += c;
	}
	std::cout << "'" << out << "'\n";
}

int main() {
	using std::string_view;

	string_view test_phrase{ " \t \r \n String with spaces  \t  \r  \n  " };
	string_view left_trimmed = trim_start(test_phrase);
	string_view right_trimmed = trim_end(test_phrase);

	show(test_phrase);
	show(left_trimmed);
	show(right_trimmed);

	string_view trimmed = trim(test_phrase);

	show(trimmed);
}
