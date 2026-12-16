// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's float repr: every value here has at most 13 decimals and is exact, so the text is "%.13f" with the
// trailing zeros trimmed (and ".0" kept on whole numbers).
import std::io, std::math, std::collections::list;

fn String repr(double v)
{
	String s = string::tformat("%.13f", v);
	usz end = s.len;
	while (s[end - 1] == '0') end--;
	if (s[end - 1] == '.') end++;
	return s[:end];
}

fn void main()
{
	List{double} a;
	a.tinit();
	String input = "3 4 2 * 1 5 - 2 3 ^ ^ / +";
	foreach (c : input.tsplit(" "))
	{
		if (c == "+" || c == "-" || c == "*" || c == "/" || c == "^")
		{
			double x = a.pop()!!;
			double y = a.pop()!!;
			switch (c[0])
			{
				case '+': a.push(y + x);
				case '-': a.push(y - x);
				case '*': a.push(y * x);
				case '/': a.push(y / x);
				default: a.push(math::pow(y, x));
			}
		}
		else
		{
			a.push(c.to_double()!!);
		}
		io::printf("%s [", c);
		foreach (i, v : a)
		{
			if (i > 0) io::printf(", ");
			io::printf("%s", repr(v));
		}
		io::printn("]");
	}
}
