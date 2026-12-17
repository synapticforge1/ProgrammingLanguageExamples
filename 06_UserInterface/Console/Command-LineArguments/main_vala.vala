// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main(string[] args) {
	for (int i = 1; i < args.length; i++) {
		print("argument #%d is %s\n", i - 1, args[i]);
	}
}
