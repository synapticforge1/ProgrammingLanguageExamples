// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code C3 solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std::io;

// Typed variadic arguments like most modern languages.
fn void print_strings(String ...strs)
{
	foreach (String s : strs) io::printn(s);
}

fn int main(String[] args)
{
	print_strings("Mary", "had", "a", "little", "lamb");
	String[] strs = { "Rosetta", "Code", "Is", "Awesome!" };
	print_strings(...strs);
	return 0;
}
