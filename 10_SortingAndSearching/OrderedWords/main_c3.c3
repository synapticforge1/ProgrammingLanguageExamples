// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::list;

fn bool is_ordered_word(String word)
{
	for (usz i = 0; i + 1 < word.len; i++)
	{
		if (word[i] > word[i + 1]) return false;
	}
	return true;
}

fn int main()
{
	char[]? data = file::load_temp("rsc/unixdict.txt");
	if (catch data) return 1;

	List{String} words;
	words.tinit();
	usz max_len = 0;

	foreach (line : ((String)data).tsplit("\n"))
	{
		String word = line.trim();
		if (word.len == 0) continue;
		if (word.len > max_len && is_ordered_word(word))
		{
			max_len = word.len;
			words.clear();
			words.push(word);
		}
		else if (word.len == max_len && is_ordered_word(word))
		{
			words.push(word);
		}
	}

	foreach (w : words.array_view()) io::printn(w);
	return 0;
}
