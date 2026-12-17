// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_cs.cs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
[Flags]
enum Permission {
	READ,
	WRITE,
	EXEC
}

[Version (deprecated = true, deprecated_since = "1.0", replacement = "add")]
int old_add (int a, int b) {
	return a + b;
}

int add (int a, int b) {
	return a + b;
}

void main () {
#if VALA_0_40
	print ("#if VALA_0_40: this Vala is 0.40 or newer\n");
#else
	print ("#if VALA_0_40: this Vala is older than 0.40\n");
#endif
#if NO_SUCH_SYMBOL
	print ("NO_SUCH_SYMBOL is defined\n");
#else
	print ("#if NO_SUCH_SYMBOL: not defined, branch skipped\n");
#endif
	var rw = Permission.READ | Permission.WRITE;
	print ("[Flags] READ | WRITE = %d, has EXEC: %s\n", (int) rw, ((rw & Permission.EXEC) != 0).to_string ());
	print ("add (2, 3) = %d\n", add (2, 3));
	print ("[Version (deprecated = true)] old_add (2, 3) = %d\n", old_add (2, 3));
}
