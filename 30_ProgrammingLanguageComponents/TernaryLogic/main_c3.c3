// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
import std::io;

alias TritOp = fn int(int, int);

fn int t_not(int a) { return -a; }
fn int t_and(int a, int b) { return a < b ? a : b; }
fn int t_or(int a, int b) { return a > b ? a : b; }
// exclusive-or: the negation of equivalence (the product)
fn int t_xor(int a, int b) { return -(a * b); }

// the operand form pads TRUE to five columns, as the other languages print it
fn String pad(int a) { return a == 1 ? "TRUE " : (a == -1 ? "FALSE" : "MAYBE"); }
fn String res(int a) { return a == 1 ? "TRUE" : (a == -1 ? "FALSE" : "MAYBE"); }

int[3] values = { -1, 1, 0 };

fn void show_op(TritOp f, String name, String sym)
{
	io::printfn("\nTrit logical %s, '%s'", name, sym);
	foreach (a : values)
	{
		foreach (b : values)
		{
			io::printfn("  %s %s %s = %s", pad(a), sym, pad(b), res(f(a, b)));
		}
	}
}

fn void main()
{
	io::printfn("\nTrit logical inverse, '~'");
	foreach (a : values)
	{
		io::printfn("  ~%s = %s", pad(a), res(t_not(a)));
	}
	show_op(&t_and, "and", "&");
	show_op(&t_or, "or", "|");
	show_op(&t_xor, "exclusive-or", "^");
}
