// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <vector>

struct Split_data {
	std::string segment;
	int index;      // index of the separator, or -1 for a plain segment
	size_t position;
};

std::vector<Split_data> multi_split(const std::string& text, const std::vector<std::string>& separators) {
	std::vector<Split_data> result;
	size_t i = 0;
	std::string segment = "";
	while ( i < text.length() ) {
		bool found = false;
		for ( size_t j = 0; j < separators.size(); j++ ) {
			const std::string& separator = separators[j];
			if ( text.substr(i, separator.length()) == separator ) {
				found = true;
				if ( ! segment.empty() ) result.push_back({ segment, -1, 0 });
				result.push_back({ "", (int)j, i });
				i += separator.length();
				segment = "";
				break;
			}
		}

		if ( ! found ) {
		  segment += text[i];
		  i += 1;
		}
	}
	if ( ! segment.empty() ) result.push_back({ segment, -1, 0 });
	return result;
}

void show(const std::string& text, const std::vector<std::string>& separators) {
	std::cout << "[";
	bool first = true;
	for ( const Split_data& splits : multi_split(text, separators) ) {
		if ( ! first ) std::cout << ", ";
		first = false;
		if ( splits.index < 0 ) std::cout << "'" << splits.segment << "'";
		else std::cout << "(" << splits.index << ", " << splits.position << ")";
	}
	std::cout << "]" << std::endl;
}

int main() {
	show("a!===b=!=c", { "==", "!=", "=" });
	show("a!===b=!=c", { "!=", "==", "=" });
}
