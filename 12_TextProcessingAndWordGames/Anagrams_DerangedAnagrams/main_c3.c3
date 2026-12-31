// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Transliterated from main_ts.ts (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::list;
import std::collections::map;

alias WordList = List{String};
alias WordMap = HashMap{String, WordList};

fn bool is_deranged(String w1, String w2)
{
	for (usz c = 0; c < w1.len; c++)
	{
		if (w1[c] == w2[c]) return false;
	}
	return true;
}

// The word's letters in sorted order (counting sort over bytes).
fn String sorted_key(String word)
{
	usz[256] counts;
	foreach (ch : word) counts[ch]++;
	char[] key = mem::talloc_array(char, word.len);
	usz pos = 0;
	for (usz b = 0; b < 256; b++)
	{
		for (usz n = 0; n < counts[b]; n++) key[pos++] = (char)b;
	}
	return (String)key;
}

fn int main()
{
	char[]? data = file::load_temp("rsc/unixdict.txt");
	if (catch data) return 1;

	WordMap anagrams;
	anagrams.tinit();
	foreach (line : ((String)data).tsplit("\n"))
	{
		String word = line.trim();
		if (word.len == 0) continue;
		String key = sorted_key(word);
		WordList? group = anagrams.get(key);
		if (catch group)
		{
			WordList fresh;
			fresh.tinit();
			fresh.push(word);
			anagrams.set(key, fresh);
		}
		else
		{
			group.push(word);
			anagrams.set(key, group);
		}
	}

	String best1;
	String best2;
	usz best_len = 0;
	anagrams.@each(; String key, WordList group)
	{
		for (sz a = 0; a < group.len(); a++)
		{
			for (sz b = a + 1; b < group.len(); b++)
			{
				if (group[a].len > best_len && is_deranged(group[a], group[b]))
				{
					best_len = group[a].len;
					best1 = group[a];
					best2 = group[b];
				}
			}
		}
	};

	io::printfn("%s %s", best1, best2);
	return 0;
}
