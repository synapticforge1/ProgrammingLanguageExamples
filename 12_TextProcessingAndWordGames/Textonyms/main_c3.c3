// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::list;
import std::sort;

const String LOCAL_PATH = "rsc/unixdict.txt";

fn char text_char(char c)
{
	switch (c)
	{
		case 'a': case 'b': case 'c': return '2';
		case 'd': case 'e': case 'f': return '3';
		case 'g': case 'h': case 'i': return '4';
		case 'j': case 'k': case 'l': return '5';
		case 'm': case 'n': case 'o': return '6';
		case 'p': case 'q': case 'r': case 's': return '7';
		case 't': case 'u': case 'v': return '8';
		case 'w': case 'x': case 'y': case 'z': return '9';
		default: return 0;
	}
}

// the digit text of a word, or false when it has a letter outside a-z
fn bool text_string(String word, char[] text)
{
	if (word.len + 1 > text.len) return false;
	foreach (i, c : word)
	{
		char d = text_char(c);
		if (d == 0) return false;
		text[i] = d;
	}
	text[word.len] = 0;
	return true;
}

struct Entry
{
	char[64] text;
	usz text_len;
	String word;
	int index;
}

fn String Entry.digits(&self)
{
	return (String)self.text[:self.text_len];
}

fn int compare_entries(Entry a, Entry b)
{
	int c = a.digits().compare_to(b.digits());
	if (c != 0) return c;
	return a.index - b.index;
}

Entry[] entries;

// first entry with the given digit text, or -1
fn int find_group(String text)
{
	int lo = 0;
	int hi = (int)entries.len;
	while (lo < hi)
	{
		int mid = (lo + hi) / 2;
		if (entries[mid].digits().compare_to(text) < 0)
		{
			lo = mid + 1;
		}
		else
		{
			hi = mid;
		}
	}
	if (lo < (int)entries.len && entries[lo].digits() == text) return lo;
	return -1;
}

fn void print_group(int start)
{
	String key = entries[start].digits();
	for (int i = start; i < (int)entries.len && entries[i].digits() == key; i++)
	{
		if (i > start) io::print(", ");
		io::print(entries[i].word);
	}
}

fn int group_end(int i)
{
	int j = i;
	String key = entries[i].digits();
	while (j < (int)entries.len && entries[j].digits() == key) j++;
	return j;
}

fn int main()
{
	char[]? data = file::load_temp(LOCAL_PATH);
	if (catch data) return 1;

	int total = 0;
	int reject = 0;
	List{Entry} list;
	list.tinit();

	foreach (i, c : data)
	{
		if (c >= 'A' && c <= 'Z') data[i] = c + 32;
	}
	foreach (tok : ((String)data).tsplit("\n"))
	{
		String p = tok.trim();
		if (p.len == 0) continue;
		total++;
		Entry e;
		if (text_string(p, e.text[..]))
		{
			e.text_len = p.len;
			e.word = p;
			e.index = (int)list.len();
			list.push(e);
		}
		else
		{
			reject++;
		}
	}
	entries = list.array_view();
	quicksort(entries, &compare_entries);

	int combos = 0;
	int textonyms = 0;
	int most = 0;
	for (int i = 0; i < (int)entries.len;)
	{
		int j = group_end(i);
		combos++;
		if (j - i > 1) textonyms++;
		if (j - i > most) most = j - i;
		i = j;
	}

	io::printfn("Read %d words from '%s'", total, LOCAL_PATH);
	io::printfn("\nThere are %d words in %s which can be represented by the Textonyms mapping.", total - reject, LOCAL_PATH);
	io::printfn("They require %d digit combinations to represent them.", combos);
	io::printfn("%d digit combinations represent Textonyms.", textonyms);
	io::printfn("\nThe numbers mapping to the most words map to %d words each:", most);
	for (int i = 0; i < (int)entries.len;)
	{
		int j = group_end(i);
		if (j - i == most)
		{
			io::printf("  %s maps to: ", entries[i].digits());
			print_group(i);
			io::printn("");
		}
		i = j;
	}

	// Interactive conversions: fixed moves instead of stdin, so the output is deterministic
	String[] script = { "269", "paw", "home", "12", "9999999999", "" };
	foreach (inp : script)
	{
		io::printfn("\nType a number or a word to get the translation and textonyms: %s", inp);
		if (inp.len == 0)
		{
			io::printn("Thank you");
			break;
		}
		bool digits = true;
		bool letters = true;
		foreach (c : inp)
		{
			if (c < '2' || c > '9') digits = false;
			if (text_char(c) == 0) letters = false;
		}
		if (digits)
		{
			int g = find_group(inp);
			if (g >= 0)
			{
				io::printf("  Number %s has the following textonyms in the dictionary: ", inp);
				print_group(g);
				io::printn("");
			}
			else
			{
				io::printfn("  Number %s has no textonyms in the dictionary.", inp);
			}
		}
		else if (letters)
		{
			char[64] num_buf;
			text_string(inp, num_buf[..]);
			String num = (String)num_buf[:inp.len];
			int g = find_group(num);
			bool in_dict = false;
			for (int i = g; g >= 0 && i < (int)entries.len && entries[i].digits() == num; i++)
			{
				if (entries[i].word == inp) in_dict = true;
			}
			io::printf("  Word %s is%s in the dictionary and is number %s with textonyms: ", inp, in_dict ? "" : "n't", num);
			if (g >= 0) print_group(g);
			io::printn("");
		}
		else
		{
			io::printfn("  I don't understand '%s'", inp);
		}
	}
	return 0;
}
