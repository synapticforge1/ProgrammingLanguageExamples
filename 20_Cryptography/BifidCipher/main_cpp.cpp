// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <cctype>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

typedef std::pair<int32_t, int32_t> point;

class Bifid {
public:
	Bifid(const int32_t n, std::string_view text) {
		if ( text.length() != static_cast<size_t>(n) * n ) {
			throw std::invalid_argument("Incorrect length of text");
		}

		this->n = n;
		grid.resize(n);
		for ( uint64_t i = 0; i < grid.size(); i++ ) {
			grid[i].resize(n);
		}

		int32_t row = 0;
		int32_t col = 0;
		for ( const char& ch : text ) {
			grid[row][col] = ch;
			coordinates[ch] = point(row, col);
			col += 1;
			if ( col == n ) {
				col = 0;
				row += 1;
			}
		}

		if ( n == 5 ) {
			coordinates['J'] = coordinates['I'];
		}
	}

	// Letters that are not in the square (spaces) are ignored.
	std::string encrypt(const std::string& text) {
		std::vector<int32_t> row_one;
		std::vector<int32_t> row_two;

		for ( const char& ch : text ) {
			auto it = coordinates.find(ch);
			if ( it != coordinates.end() ) {
				row_one.push_back(it->second.first);
				row_two.push_back(it->second.second);
			}
		}

		row_one.insert(row_one.end(), row_two.begin(), row_two.end());
		std::string result;
		for ( uint64_t i = 0; i + 1 < row_one.size(); i += 2 ) {
			result += grid[row_one[i]][row_one[i + 1]];
		}
		return result;
	}

	std::string decrypt(const std::string& text) {
		std::vector<int32_t> row;
		for ( const char& ch : text ) {
			auto it = coordinates.find(ch);
			if ( it != coordinates.end() ) {
				row.push_back(it->second.first);
				row.push_back(it->second.second);
			}
		}

		const uint64_t middle = row.size() / 2;
		std::string result;
		for ( uint64_t i = 0; i < middle; i++ ) {
			result += grid[row[i]][row[i + middle]];
		}
		return result;
	}

	// Prints the square the way Python's pprint prints a tuple of tuples.
	void display() const {
		for ( int32_t r = 0; r < n; r++ ) {
			std::string line = ( r == 0 ) ? "((" : " (";
			for ( int32_t c = 0; c < n; c++ ) {
				if ( c > 0 ) {
					line += ", ";
				}
				line += '\'';
				line += grid[r][c];
				line += '\'';
			}
			line += ( r == n - 1 ) ? "))" : "),";
			std::cout << line << std::endl;
		}
	}

private:
	int32_t n;
	std::vector<std::vector<char>> grid;
	std::unordered_map<char, point> coordinates;
};

void run_test(Bifid& bifid, const std::string& message) {
	bifid.display();
	std::cout << "Message  : " << message << std::endl;
	const std::string encrypted = bifid.encrypt(message);
	std::cout << "Encrypted: " << encrypted << std::endl;
	const std::string decrypted = bifid.decrypt(encrypted);
	std::cout << "Decrypted: " << decrypted << std::endl;
	std::cout << std::endl;
}

int main() {
	std::string text = "The invasion will start on the first of January";
	std::transform(text.begin(), text.end(), text.begin(), [](unsigned char c) { return std::toupper(c); });
	std::string text_no_j = text;
	std::replace(text_no_j.begin(), text_no_j.end(), 'J', 'I');

	Bifid typical(5, "ABCDEFGHIKLMNOPQRSTUVWXYZ");
	Bifid example(5, "BGWKZQPNDSIOAXEFCLUMTHYVR");
	Bifid playfire(5, "PLAYFIREXMBCDGHKNOQSTUVWZ");
	Bifid alnum(6, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789");

	run_test(typical, "ATTACKATDAWN");
	run_test(example, "FLEEATONCE");
	run_test(typical, "FLEEATONCE");
	run_test(playfire, text_no_j);
	run_test(alnum, text);
	return 0;
}
