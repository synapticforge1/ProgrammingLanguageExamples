// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Transliterated from main_rs.rs (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn String tf(bool b)
{
	if (b)
	{
		return "True";
	}
	return "False";
}

fn bool matches_at(String s, String sub, sz pos)
{
	if (pos + sub.len > s.len) return false;
	return s[pos:sub.len] == sub;
}

fn int main()
{
	String s1 = "abracadabra";
	String s2 = "abra";
	io::printfn("%s begins with %s: %s", s1, s2, tf(matches_at(s1, s2, 0)));
	io::printfn("%s ends with %s: %s", s1, s2, tf(s1.len >= s2.len && matches_at(s1, s2, s1.len - s2.len)));
	bool found = false;
	for (sz i = 0; i + s2.len <= s1.len; i++)
	{
		if (matches_at(s1, s2, i))
		{
			if (found)
			{
				io::print(", ");
			}
			else
			{
				io::printf("%s contains %s at these indices: ", s1, s2);
			}
			io::printf("%d", i);
			found = true;
		}
	}
	if (found)
	{
		io::printn("");
	}
	else
	{
		io::printfn("%s does not contain %s.", s1, s2);
	}
	return 0;
}
