// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::list;

List{String} words;

// Returns true if strings s1 and s2 (same length) differ by exactly one character.
fn bool one_away(String s1, String s2)
{
	int diff = 0;
	for (usz i = 0; i < s1.len; i++)
	{
		if (s1[i] != s2[i])
		{
			diff++;
			if (diff > 1) return false;
		}
	}
	return diff == 1;
}

fn int find(String w)
{
	for (int i = 0; i < (int)words.len(); i++)
	{
		if (words[i] == w) return i;
	}
	return -1;
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
fn void word_ladder(String from, String to)
{
	int s = find(from);
	int t = find(to);
	if (s < 0)
	{
		io::printfn("Word '%s' not in dictionary.", from);
		return;
	}
	if (t < 0)
	{
		io::printfn("Word '%s' not in dictionary.", to);
		return;
	}
	usz len = from.len;
	int count = (int)words.len();
	int[] parent = mem::talloc_array(int, count);
	int[] queue = mem::talloc_array(int, count);
	for (int i = 0; i < count; i++) parent[i] = -2;
	int head = 0;
	int tail = 0;
	parent[s] = -1;
	queue[tail++] = s;
	while (head < tail)
	{
		int cur = queue[head++];
		for (int i = 0; i < count; i++)
		{
			if (parent[i] != -2 || words[i].len != len || !one_away(words[i], words[cur])) continue;
			parent[i] = cur;
			if (i == t)
			{
				int[256] path;
				int n = 0;
				for (int k = i; k != -1; k = parent[k]) path[n++] = k;
				for (int k = n - 1; k >= 0; k--)
				{
					io::print(words[path[k]]);
					io::print(k > 0 ? " -> " : "\n");
				}
				return;
			}
			queue[tail++] = i;
		}
	}
	io::printfn("%s can not be turned into %s", from, to);
}

fn int main()
{
	char[]? data = file::load_temp("rsc/unixdict.txt");
	if (catch data) return 1;

	words.tinit();
	foreach (&c : data)
	{
		if (*c >= 'A' && *c <= 'Z') *c += 32;
	}
	foreach (line : ((String)data).tsplit("\n"))
	{
		String w = line.trim();
		if (w.len == 0) continue;
		words.push(w);
	}
	word_ladder("boy", "man");
	word_ladder("girl", "lady");
	word_ladder("john", "jane");
	word_ladder("alien", "drool");
	word_ladder("child", "adult");
	return 0;
}
