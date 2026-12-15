// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
string swapcase(string s) {
	var sb = new StringBuilder();
	for (int i = 0; i < s.length; i++) {
		char c = s[i];
		if (c >= 'A' && c <= 'Z') sb.append_c(c + 32);
		else if (c >= 'a' && c <= 'z') sb.append_c(c - 32);
		else sb.append_c(c);
	}
	return sb.str;
}

string capitalize(string s) {
	if (s.length == 0) return s;
	return s.substring(0, 1).up() + s.substring(1).down();
}

// like Python's str.title(): a letter after a non-letter starts a word
string title(string s) {
	var sb = new StringBuilder();
	bool prev_alpha = false;
	for (int i = 0; i < s.length; i++) {
		char c = s[i];
		bool a = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
		if (a) sb.append_c(prev_alpha ? c.tolower() : c.toupper());
		else sb.append_c(c);
		prev_alpha = a;
	}
	return sb.str;
}

// like Python's string.capwords(): capitalize each space-separated word
string capwords(string s) {
	string[] words = s.split(" ");
	for (int i = 0; i < words.length; i++) words[i] = capitalize(words[i]);
	return string.joinv(" ", words);
}

void main() {
	string s = "alphaBETA";
	// stores ALPHABETA to string
	string s_upper = s.up();
	// stores alphabeta to string
	string s_lower = s.down();
	print("%s\n", s_upper);
	print("%s\n", s_lower);
	print("%s\n", swapcase(s));
	print("%s\n", capitalize("fOo bAR"));
	print("%s\n", title("fOo bAR"));
	print("%s\n", capwords("fOo bAR"));
	print("%s\n", title("foo's bar"));
	print("%s\n", capwords("foo's bar"));
}
