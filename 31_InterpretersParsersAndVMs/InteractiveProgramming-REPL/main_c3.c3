// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
module rosettacode;

import std::io;

fn String f(String a, String b, String sep)
{
	return string::tformat("%s%s%s%s", a, sep, sep, b);
}

fn int main(String[] args)
{
	io::printn(f("Rosetta", "Code", ":"));
	return 0;
}
