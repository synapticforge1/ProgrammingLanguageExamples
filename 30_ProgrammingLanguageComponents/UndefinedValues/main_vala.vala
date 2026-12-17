// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala forbids reading an unassigned local; a nullable type (Variant?) holds null for "undefined".
Variant? name = null;

void check(string which) {
	if (name == null)
		print("name is undefined at %s check\n", which);
}

void main() {
	check("first");
	name = new Variant.string("Chocolate");
	check("second");
	name = null;
	check("third");
	name = new Variant.int32(42);
	check("fourth");
	print("Done\n");
}
