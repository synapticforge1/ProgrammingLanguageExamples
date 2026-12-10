// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to a fixed script and the local word list. See ATTRIBUTION.md.
#include <algorithm>
#include <array>
#include <cctype>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <string>
#include <unordered_set>
#include <vector>

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scripted_input instead of the keyboard, and the start word is fixed.
const std::string START_WORD = "boat";
const std::vector<std::string> scripted_input = { "alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty" };
uint32_t script_pos = 0;

// Stand-in for std::getline(std::cin, ...): print the prompt and the next scripted line.
std::string read_line(const std::string& prompt) {
	const std::string& line = scripted_input[script_pos++];
	std::cout << prompt << line << std::endl;
	return line;
}

std::vector<std::string> request_player_names() {
	std::string line = read_line("Space separated list of contestants (leave empty for single player): ");
	std::vector<std::string> player_names;
	size_t i = 0;
	while ( i < line.size() ) {
		while ( i < line.size() && std::isspace(static_cast<unsigned char>(line[i])) ) i++;
		size_t start = i;
		while ( i < line.size() && ! std::isspace(static_cast<unsigned char>(line[i])) ) i++;
		if ( i > start ) {
			std::string name = line.substr(start, i - start);
			for ( char& c : name ) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
			name[0] = static_cast<char>(std::toupper(static_cast<unsigned char>(name[0])));
			player_names.emplace_back(name);
		}
	}
	if ( player_names.empty() ) {
		player_names.emplace_back("User");
	}
	return player_names;
}

bool is_letter_removed(const std::string& previous_word, const std::string& current_word) {
	for ( uint64_t i = 0; i < previous_word.length(); ++i ) {
		if ( current_word == previous_word.substr(0, i) + previous_word.substr(i + 1) ) {
			return true;
		}
	}
	return false;
}

bool is_letter_added(const std::string& previous_word, const std::string& current_word) {
	return is_letter_removed(current_word, previous_word);
}

bool is_letter_changed(const std::string& previous_word, const std::string& current_word) {
	if ( previous_word.length() != current_word.length() ) {
		return false;
	}

	uint32_t difference_count = 0;
	for ( uint64_t i = 0; i < current_word.length(); ++i ) {
		difference_count += ( current_word[i] == previous_word[i] ) ? 0 : 1;
	}
	return difference_count == 1;
}

bool is_wordiff(const std::string& current_word,
		        const std::vector<std::string>& words_used,
				const std::unordered_set<std::string>& dictionary, bool comment) {
	if ( dictionary.find(current_word) == dictionary.end() ) {
		if ( comment ) std::cout << "That word is not in my dictionary" << std::endl;
		return false;
	}
	if ( std::find(words_used.begin(), words_used.end(), current_word) != words_used.end() ) {
		if ( comment ) std::cout << "That word was already used." << std::endl;
		return false;
	}

	const std::string& previous_word = words_used.back();
	if ( current_word.length() < previous_word.length() ) {
		bool ok = is_letter_removed(previous_word, current_word);
		if ( ! ok && comment ) std::cout << "Word is not derived by removal of one letter." << std::endl;
		return ok;
	} else if ( current_word.length() > previous_word.length() ) {
		std::array<int, 26> diff{};
		for ( char c : current_word ) diff[c - 'a']++;
		for ( char c : previous_word ) diff[c - 'a']--;
		int extra = 0;
		for ( int d : diff ) if ( d > 0 ) extra += d;
		if ( extra != 1 ) {
			if ( comment ) std::cout << "More than one character insertion difference." << std::endl;
			return false;
		}
		bool ok = is_letter_added(previous_word, current_word);
		if ( ! ok && comment ) std::cout << "Word is not derived by insertion of one letter." << std::endl;
		return ok;
	}
	bool ok = is_letter_changed(previous_word, current_word);
	if ( ! ok && comment ) std::cout << "More or less than exactly one character changed." << std::endl;
	return ok;
}

// Valid alternative words in alphabetical order, at most ten of them.
std::vector<std::string> could_have_entered(const std::vector<std::string>& words_used,
										    const std::unordered_set<std::string>& dictionary) {
	std::vector<std::string> result;
	for ( const std::string& word : dictionary ) {
		if ( std::find(words_used.begin(), words_used.end(), word) == words_used.end()
			&& is_wordiff(word, words_used, dictionary, false) ) {
			result.emplace_back(word);
		}
	}
	std::sort(result.begin(), result.end());
	if ( result.size() > 10 ) result.resize(10);
	return result;
}

int main() {
	std::cout << "--- WELCOME TO WORDIFF ---" << std::endl;
	std::cout << "HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter." << std::endl;
	std::cout << "Example: CAT -> COAT -> BOAT -> BOT" << std::endl;
	std::cout << std::string(26, '-') << std::endl;

	std::cout << "Initializing dictionary..." << std::endl;
	std::unordered_set<std::string> dictionary;
	std::ifstream file_stream("rsc/words.txt");
	std::string line;
	while ( std::getline(file_stream, line) ) {
		size_t b = line.find_first_not_of(" \t\r\n");
		size_t e = line.find_last_not_of(" \t\r\n");
		if ( b == std::string::npos ) continue;
		std::string word = line.substr(b, e - b + 1);
		bool ok = word.length() >= 3;
		for ( char& c : word ) {
			c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
			if ( c < 'a' || c > 'z' ) ok = false;
		}
		if ( ok ) dictionary.insert(word);
	}
	if ( dictionary.empty() ) {
		std::cout << "Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists." << std::endl;
		return 0;
	}

	// The start word must be three or four letters long
	if ( dictionary.find(START_WORD) == dictionary.end() || ( START_WORD.length() != 3 && START_WORD.length() != 4 ) ) {
		std::cout << "bad start word" << std::endl;
		return 1;
	}
	std::vector<std::string> words_used;
	words_used.emplace_back(START_WORD);

	std::vector<std::string> player_names = request_player_names();
	std::cout << "\nStarting word: " << START_WORD << std::endl;

	for ( uint32_t turn = 0; ; ++turn ) {
		const std::string& name = player_names[turn % player_names.size()];
		std::string current_word = read_line(name + " (" + words_used.back() + "): ");
		current_word.erase(0, current_word.find_first_not_of(" \t"));
		current_word.erase(current_word.find_last_not_of(" \t") + 1);
		for ( char& c : current_word ) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
		if ( is_wordiff(current_word, words_used, dictionary, true) ) {
			words_used.emplace_back(current_word);
		} else {
			std::cout << "\nGAME OVER " << name << "!" << std::endl;
			std::vector<std::string> missed_words = could_have_entered(words_used, dictionary);
			if ( ! missed_words.empty() ) {
				std::cout << "You could have used: ";
				for ( size_t i = 0; i < missed_words.size(); ++i ) {
					std::cout << ( i ? ", " : "" ) << missed_words[i];
				}
				std::cout << std::endl;
			}
			break;
		}
	}
}
