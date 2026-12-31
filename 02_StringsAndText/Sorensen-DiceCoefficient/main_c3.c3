// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Tokens are slices of the lowercased text (bigrams are two UTF-8 code points); the multiset intersection marks
// each matched token of the second phrase as used. Lowercasing is ASCII only (the test data has no other capitals).
import std::io;
import std::io::file;

fn usz cplen(char c)
{
	if (c >= 0xF0) return 4;
	if (c >= 0xE0) return 3;
	if (c >= 0xC0) return 2;
	return 1;
}

// convert a phrase into bigram tokens of its words; returns the number of tokens
fn usz tokenizetext(String txt, String[] tokens)
{
	char[] buf = mem::talloc_array(char, (sz)(txt.len));
	foreach (i, c : txt) buf[i] = (c >= 'A' && c <= 'Z') ? (char)(c + 32) : c;
	String lower = (String)buf;
	usz n = 0;
	usz i = 0;
	while (i < lower.len)
	{
		if (lower[i] == ' ')
		{
			i++;
			continue;
		}
		usz ws = i;
		while (i < lower.len && lower[i] != ' ') i++;
		String word = lower[ws:i - ws];
		usz pos = 0;
		usz prev = 0;
		usz count = 0;
		while (pos < word.len)
		{
			usz step = cplen(word[pos]);
			if (count >= 1)
			{
				tokens[n] = word[prev:pos + step - prev];
				n++;
			}
			prev = pos;
			pos += step;
			count++;
		}
		if (count == 1)
		{
			tokens[n] = word;
			n++;
		}
	}
	return n;
}

// Sorenson-Dice similarity of multisets
fn double sorenson_dice(String text1, String text2)
{
	String[] bc1 = mem::talloc_array(String, (sz)(text1.len + 1));
	String[] bc2 = mem::talloc_array(String, (sz)(text2.len + 1));
	bool[] used = mem::talloc_array(bool, (sz)(text2.len + 1));
	usz n1 = tokenizetext(text1, bc1);
	usz n2 = tokenizetext(text2, bc2);
	for (usz j = 0; j < n2; j++) used[j] = false;
	usz inter = 0;
	for (usz i = 0; i < n1; i++)
	{
		for (usz j = 0; j < n2; j++)
		{
			if (!used[j] && bc1[i] == bc2[j])
			{
				used[j] = true;
				inter++;
				break;
			}
		}
	}
	return 2.0 * (double)inter / (double)(n1 + n2);
}

// byte order comparison
fn int cmp_text(String a, String b)
{
	usz n = a.len < b.len ? a.len : b.len;
	for (usz i = 0; i < n; i++)
	{
		if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
	}
	if (a.len == b.len) return 0;
	return a.len < b.len ? -1 : 1;
}

fn void main()
{
	char[] data = file::load_temp("rsc/tasklist_sorenson.txt")!!;
	String text = (String)data;
	String[] alltasks = text.tsplit("\n");
	usz count = alltasks.len;
	double[] vals = mem::talloc_array(double, (sz)(count));
	bool[] picked = mem::talloc_array(bool, (sz)(count));
	String[4] tests = { "Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers" };
	foreach (testtext : tests)
	{
		for (usz i = 0; i < count; i++)
		{
			vals[i] = sorenson_dice(testtext, alltasks[i]);
			picked[i] = false;
		}
		io::printfn("\n%s:", testtext);
		// the five best: value descending, ties by task text descending
		for (int r = 0; r < 5; r++)
		{
			int best = -1;
			for (usz i = 0; i < count; i++)
			{
				if (picked[i]) continue;
				if (best < 0 || vals[i] > vals[best] || (vals[i] == vals[best] && cmp_text(alltasks[i], alltasks[best]) > 0)) best = (int)i;
			}
			picked[best] = true;
			io::printfn("  %.6f  %s", vals[best], alltasks[best]);
		}
	}
}
