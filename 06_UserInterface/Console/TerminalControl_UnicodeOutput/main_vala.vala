// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
void main() {
	string loc = "";
	foreach (unowned string name in new string[] { "LC_ALL", "LC_CTYPE", "LANG" }) {
		string? v = Environment.get_variable(name);
		if (v != null && v != "") {
			loc = v;
			break;
		}
	}
	if (!loc.up().contains("UTF")) {
		stderr.printf("Unicode support is not announced by the locale.\n");
	}
	print("\u25b3\n");
}
