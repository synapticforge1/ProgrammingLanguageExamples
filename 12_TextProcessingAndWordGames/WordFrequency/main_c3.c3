// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::list;
import std::collections::map;
import std::sort;

struct WordCount
{
	String word;
	usz count;
	usz first; // index of first occurrence: breaks ties, like Python's Counter
}

// Decode one UTF-8 code point at text[*i], advancing *i.
fn uint next_cp(char[] t, usz* i)
{
	uint c = t[*i];
	(*i)++;
	int extra = c >= 0xF0 ? 3 : c >= 0xE0 ? 2 : c >= 0xC0 ? 1 : 0;
	if (extra > 0)
	{
		c &= 0x3F >> extra;
		while (extra > 0 && *i < t.len)
		{
			c = (c << 6) | (t[*i] & 0x3F);
			(*i)++;
			extra--;
		}
	}
	return c;
}

// Like Python's \w for this text: letters, digits and '_' (Latin-1 and Latin Extended-A letters, vulgar fractions).
fn bool is_word(uint c)
{
	if (c < 0x80)
	{
		return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
	}
	if (c == 0xAA || c == 0xB5 || c == 0xBA || c == 0xB2 || c == 0xB3 || c == 0xB9 || (c >= 0xBC && c <= 0xBE))
	{
		return true;
	}
	return (c >= 0xC0 && c <= 0xFF && c != 0xD7 && c != 0xF7) || (c >= 0x100 && c <= 0x17F);
}

fn uint to_lower(uint c)
{
	if (c >= 'A' && c <= 'Z') return c + 32;
	if ((c >= 0xC0 && c <= 0xDE && c != 0xD7) || c == 0x152)
	{
		return c == 0x152 ? 0x153 : c + 32;
	}
	return c;
}

fn void put_utf8(List{char}* out, uint c)
{
	if (c < 0x80)
	{
		out.push((char)c);
	}
	else if (c < 0x800)
	{
		out.push((char)(0xC0 | (c >> 6)));
		out.push((char)(0x80 | (c & 0x3F)));
	}
	else
	{
		out.push((char)(0xE0 | (c >> 12)));
		out.push((char)(0x80 | ((c >> 6) & 0x3F)));
		out.push((char)(0x80 | (c & 0x3F)));
	}
}

HashMap{String, usz} index;
List{WordCount} words;

fn void add_word(List{char}* w)
{
	String key = (String)w.array_view();
	if (try idx = index.get(key))
	{
		words[(sz)idx].count++;
		return;
	}
	String copy = key.copy(mem);
	index.set(copy, (usz)words.len());
	words.push({ copy, 1, (usz)words.len() });
}

fn int compare_word_count(WordCount a, WordCount b)
{
	if (a.count > b.count) return -1;
	if (a.count < b.count) return 1;
	if (a.first < b.first) return -1;
	return a.first > b.first ? 1 : 0;
}

fn bool get_top_words(String filename, usz count)
{
	char[]? text = file::load(mem, filename);
	if (catch text)
	{
		io::eprintfn("cannot open %s", filename);
		return false;
	}
	index.init(mem);
	words.init(mem);

	List{char} word;
	word.init(mem);
	usz i = 0;
	while (i < text.len)
	{
		uint c = next_cp(text, &i);
		if (is_word(c))
		{
			put_utf8(&word, to_lower(c));
		}
		else if (word.len() > 0)
		{
			add_word(&word);
			word.clear();
		}
	}
	if (word.len() > 0) add_word(&word);

	// Sort words in decreasing order of frequency
	WordCount[] sorted = words.array_view();
	std::sort::quicksort(sorted, &compare_word_count);

	// Print the most common words
	if (count > sorted.len) count = sorted.len;
	io::printfn("%10s %6s", "WORD", "COUNT");
	for (usz k = 0; k < count; k++)
	{
		io::printfn("%10s %6d", sorted[k].word, sorted[k].count);
	}
	return true;
}

fn int main()
{
	if (!get_top_words("rsc/les_mis_135-0.txt", 10)) return 1;
	return 0;
}
