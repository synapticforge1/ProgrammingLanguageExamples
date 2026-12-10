// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::core::string;

// which pre-transform (features 6-9) a list uses before the natural-sort preprocessing
enum Pre { NONE, TITLE, ACCENTS, LIGATURES, REPLACEMENTS }

struct Test
{
	String[] list;
	Pre pre;
	bool disp;
}

const String[] ACCENTS_TBL = {
	"À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C",
	"È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I",
	"Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O",
	"Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y",
	"à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c",
	"è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i",
	"ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o",
	"ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y"
};
const String[] LIGATURES_TBL = { "Æ", "AE", "Ĳ", "IJ", "Œ", "OE", "æ", "ae", "ĳ", "ij", "œ", "oe" };
const String[] REPLACEMENTS_TBL = { "ß", "ss", "ſ", "s", "ʒ", "s" };
const String[] DISPLAY_TBL = { "\t", "\\t", "\n", "\\n", "\x0b", "\\u000b", "\x0c", "\\u000c", "\r", "\\r" };

// replace every occurrence of pairs[2k] by pairs[2k+1], trying the pairs in order at each position
fn String replace_all(String s, String[] pairs)
{
	DString out = dstring::temp();
	usz i = 0;
	while (i < s.len)
	{
		bool hit = false;
		for (usz k = 0; k < pairs.len; k += 2)
		{
			String from = pairs[k];
			if (i + from.len <= s.len && s[i:from.len] == from)
			{
				out.append(pairs[k + 1]);
				i += from.len;
				hit = true;
				break;
			}
		}
		if (!hit)
		{
			out.append_char(s[i]);
			i++;
		}
	}
	return out.str_view();
}

// features 6-9 (not in the RC Go code)
fn String title(String s)
{
	String[3] prefixes = { "the ", "an ", "a " };
	foreach (p : prefixes)
	{
		if (s.len >= p.len)
		{
			bool same = true;
			for (usz i = 0; i < p.len; i++)
			{
				char c = s[i];
				if (c >= 'A' && c <= 'Z') c += 32;
				if (c != p[i]) { same = false; break; }
			}
			if (same) return s[p.len..];
		}
	}
	return s;
}

fn bool is_space(char c) => c == ' ' || (c >= 9 && c <= 13);
fn bool is_digit(char c) => c >= '0' && c <= '9';

// RC preprocessing: collapse whitespace runs to one space, trim, lower-case
fn String normalize(String s)
{
	DString out = dstring::temp();
	bool gap = false;
	foreach (c : s)
	{
		if (is_space(c))
		{
			gap = true;
			continue;
		}
		if (gap && out.len() > 0) out.append_char(' ');
		gap = false;
		out.append_char(c >= 'A' && c <= 'Z' ? c + 32 : c);
	}
	return out.str_view();
}

fn String key_of(String s, Pre pre)
{
	switch (pre)
	{
		case TITLE: s = title(s);
		case ACCENTS: s = replace_all(s, ACCENTS_TBL);
		case LIGATURES: s = replace_all(s, LIGATURES_TBL);
		case REPLACEMENTS: s = replace_all(s, REPLACEMENTS_TBL);
		default: break;
	}
	return normalize(s);
}

// end of the digit run (or non-digit run) that starts at i
fn usz run_end(String s, usz i)
{
	bool d = is_digit(s[i]);
	while (i < s.len && is_digit(s[i]) == d) i++;
	return i;
}

fn int cmp_bytes(String a, String b)
{
	usz n = a.len < b.len ? a.len : b.len;
	for (usz i = 0; i < n; i++)
	{
		if (a[i] < b[i]) return -1;
		if (a[i] > b[i]) return 1;
	}
	if (a.len < b.len) return -1;
	if (a.len > b.len) return 1;
	return 0;
}

// rule 2 of "numeric sub-fields" from the talk page: compare the strings token by token;
// a number is less than a string, numbers compare by value, strings by code point
fn int natural_cmp(String a, String b)
{
	usz i = 0;
	usz j = 0;
	while (i < a.len && j < b.len)
	{
		usz ie = run_end(a, i);
		usz je = run_end(b, j);
		bool da = is_digit(a[i]);
		bool db = is_digit(b[j]);
		int c;
		if (da && db)
		{
			String na = a[i:ie - i];
			String nb = b[j:je - j];
			while (na.len > 0 && na[0] == '0') na = na[1..];
			while (nb.len > 0 && nb[0] == '0') nb = nb[1..];
			if (na.len != nb.len)
			{
				c = na.len < nb.len ? -1 : 1;
			}
			else
			{
				c = cmp_bytes(na, nb);
			}
		}
		else if (da)
		{
			c = -1;
		}
		else if (db)
		{
			c = 1;
		}
		else
		{
			c = cmp_bytes(a[i:ie - i], b[j:je - j]);
		}
		if (c != 0) return c;
		i = ie;
		j = je;
	}
	if (i < a.len) return 1;
	if (j < b.len) return -1;
	return 0;
}

fn void main()
{
	Test[9] tests = {
		{ { "ignore leading spaces: 2-2", " ignore leading spaces: 2-1",
		    "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1" }, NONE, false },
		{ { "ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1",
		    "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1" }, NONE, false },
		{ { "Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\x0cspaces: 3-1",
		    "Equiv.\x0bspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2" }, NONE, true },
		{ { "cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1",
		    "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1" }, NONE, false },
		{ { "foo100bar99baz0.txt", "foo100bar10baz0.txt",
		    "foo1000bar99baz10.txt", "foo1000bar99baz9.txt" }, NONE, false },
		{ { "The Wind in the Willows", "The 40th step more",
		    "The 39 steps", "Wanda" }, TITLE, false },
		{ { "Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1",
		    "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1" }, ACCENTS, false },
		{ { "Ĳ ligatured ij", "no ligature" }, LIGATURES, false },
		{ { "Start with an ʒ: 2-2", "Start with an ſ: 2-1",
		    "Start with an ß: 2+0", "Start with an s: 2+1" }, REPLACEMENTS, false },
	};

	io::printn("The 9 string lists, sorted 'naturally':\n");
	foreach (t, test : tests)
	{
		if (t > 0) io::printn("");
		usz n = test.list.len;
		String[6] items;
		String[6] keys;
		foreach (i, s : test.list)
		{
			items[i] = s;
			keys[i] = key_of(s, test.pre);
		}
		// insertion sort on the keys (stable)
		for (usz i = 1; i < n; i++)
		{
			String k = keys[i];
			String it = items[i];
			usz j = i;
			while (j > 0 && natural_cmp(keys[j - 1], k) > 0)
			{
				keys[j] = keys[j - 1];
				items[j] = items[j - 1];
				j--;
			}
			keys[j] = k;
			items[j] = it;
		}
		for (usz i = 0; i < n; i++)
		{
			String shown = test.disp ? replace_all(items[i], DISPLAY_TBL) : items[i];
			io::printfn("'%s'", shown);
		}
	}
}
