// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string encode(string s) {
	var sb = new StringBuilder();
	uint8[] data = s.data;
	foreach (uint8 c in data) {
		bool alnum = (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z');
		if (alnum) {
			sb.append_c((char) c);
		} else {
			sb.append("%%%02X".printf(c));
		}
	}
	return sb.str;
}

void main() {
	print("%s\n", encode("http://foo bar/"));
	print("%s\n", encode("Hello, World! ~-._*'()+ é€"));
}
