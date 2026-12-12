// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// Decode a UTF-8 string into code points; returns the count.
fn int decode(String s, uint[] cp)
{
	int n = 0;
	usz i = 0;
	while (i < s.len)
	{
		uint c = s[i];
		i++;
		int extra = c < 0x80 ? 0 : c < 0xE0 ? 1 : c < 0xF0 ? 2 : 3;
		uint v = extra == 0 ? c : c & (0x3Fu >> extra);
		while (extra > 0)
		{
			v = (v << 6) | ((uint)s[i] & 0x3F);
			i++;
			extra--;
		}
		cp[n] = v;
		n++;
	}
	return n;
}

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
fn void wordle(uint[] answer, uint[] guess, int n, int[] result)
{
	uint[64] answer2;
	for (int i = 0; i < n; i++) answer2[i] = answer[i];
	for (int i = 0; i < n; i++)
	{
		result[i] = 0;
		if (guess[i] == answer2[i])
		{
			answer2[i] = 0;
			result[i] = 2;
		}
	}
	for (int i = 0; i < n; i++)
	{
		if (result[i] == 2) continue;
		for (int j = 0; j < n; j++)
		{
			if (answer2[j] == guess[i])
			{
				answer2[j] = 0;
				result[i] = 1;
				break;
			}
		}
	}
}

fn void main()
{
	String[3] names = { "gray", "amber", "green" };
	String[2][10] pairs = {
		{ "ALLOW", "LOLLY" },
		{ "CHANT", "LATTE" },
		{ "ROBIN", "ALERT" },
		{ "ROBIN", "SONIC" },
		{ "ROBIN", "ROBIN" },
		{ "BULLY", "LOLLY" },
		{ "ADAPT", "S\xC3\x85L\xC3\x85\x44" },
		{ "Ukraine", "Ukra\xC3\xADne" },
		{ "BBAAB", "BBBBBAA" },
		{ "BBAABBB", "AABBBAA" }
	};
	io::printf("Target -> Guess -> Scores\n\n");
	for (int i = 0; i < 10; i++)
	{
		uint[64] a;
		uint[64] g;
		int[64] res;
		int na = decode(pairs[i][0], &a);
		int ng = decode(pairs[i][1], &g);
		if (na != 5)
		{
			io::printfn("%s: Expected 5 character target.", pairs[i][0]);
		}
		else if (ng != 5)
		{
			io::printfn("%s: Expected 5 character guess.", pairs[i][1]);
		}
		else
		{
			wordle(&a, &g, 5, &res);
			io::printf("%s -> %s -> [", pairs[i][0], pairs[i][1]);
			for (int j = 0; j < 5; j++)
			{
				if (j > 0) io::printf(", ");
				io::printf("%d", res[j]);
			}
			io::printf("] ->");
			for (int j = 0; j < 5; j++) io::printf(" %s", names[res[j]]);
			io::printn("");
		}
	}
}
