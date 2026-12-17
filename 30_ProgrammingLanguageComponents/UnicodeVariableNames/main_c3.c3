// Rosetta Code: Unicode variable names - https://rosettacode.org/wiki/Unicode_variable_names
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 identifiers are ASCII only, so this program names the variable delta instead of Δ.
import std::io;

fn void main()
{
	int delta = 1;
	delta++;
	io::printfn("%d", delta);
}
