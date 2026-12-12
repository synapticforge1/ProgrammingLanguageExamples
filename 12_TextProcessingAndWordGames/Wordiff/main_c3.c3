// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::list;
import std::collections::map;
import std::sort;

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scripted_input instead of the keyboard, and the start word is fixed.
const String START_WORD = "boat";
String[8] scripted_input = { "alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty" };
int script_pos = 0;

// read_line stands in for reading a line: print the prompt and the next scripted line.
fn String read_line(String prompt)
{
	String line = scripted_input[script_pos];
	script_pos++;
	io::printfn("%s%s", prompt, line);
	return line;
}

fn bool valid_word(String w)
{
	if (w.len < 3) return false;
	foreach (c : w)
	{
		if (c < 'a' || c > 'z') return false;
	}
	return true;
}

fn bool contains(String[] list, String w)
{
	foreach (x : list)
	{
		if (x == w) return true;
	}
	return false;
}

// without reports whether s with the byte at index i removed equals t.
fn bool without(String s, usz i, String t)
{
	if (s.len - 1 != t.len) return false;
	return s[:i] == t[:i] && s[i + 1..] == t[i..];
}

fn bool is_wordiff_removal(String word, String prev, bool comment)
{
	bool ans = false;
	for (usz i = 0; i < prev.len; i++)
	{
		if (without(prev, i, word))
		{
			ans = true;
			break;
		}
	}
	if (!ans && comment) io::printn("Word is not derived by removal of one letter.");
	return ans;
}

fn bool is_wordiff_insertion(String word, String prev, bool comment)
{
	int[26] diff;
	foreach (c : word) diff[c - 'a']++;
	foreach (c : prev) diff[c - 'a']--;
	int extra = 0;
	foreach (d : diff)
	{
		if (d > 0) extra += d;
	}
	if (extra != 1)
	{
		if (comment) io::printn("More than one character insertion difference.");
		return false;
	}
	bool ans = false;
	for (usz i = 0; i < word.len; i++)
	{
		if (without(word, i, prev))
		{
			ans = true;
			break;
		}
	}
	if (!ans && comment) io::printn("Word is not derived by insertion of one letter.");
	return ans;
}

fn bool is_wordiff_change(String word, String prev, bool comment)
{
	int diffcount = 0;
	for (usz i = 0; i < word.len; i++)
	{
		if (word[i] != prev[i]) diffcount++;
	}
	if (diffcount != 1)
	{
		if (comment) io::printn("More or less than exactly one character changed.");
		return false;
	}
	return true;
}

fn bool is_wordiff(String[] wordiffs, String word, HashMap{String, bool}* dic, bool comment)
{
	if (!dic.has_key(word))
	{
		if (comment) io::printn("That word is not in my dictionary");
		return false;
	}
	if (contains(wordiffs, word))
	{
		if (comment) io::printn("That word was already used.");
		return false;
	}
	String prev = wordiffs[wordiffs.len - 1];
	if (word.len < prev.len) return is_wordiff_removal(word, prev, comment);
	if (word.len > prev.len) return is_wordiff_insertion(word, prev, comment);
	return is_wordiff_change(word, prev, comment);
}

fn int main()
{
	io::printn("--- WELCOME TO WORDIFF ---");
	io::printn("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
	io::printn("Example: CAT -> COAT -> BOAT -> BOT");
	io::printn("--------------------------");

	io::printn("Initializing dictionary...");
	HashMap{String, bool} dic;
	dic.tinit();
	char[]? data = file::load_temp("rsc/words.txt");
	if (catch data)
	{
		io::printn("File not found: rsc/words.txt");
		io::printn("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
		return 0;
	}
	foreach (line : ((String)data).tsplit("\n"))
	{
		String w = line.trim().to_lower_tcopy();
		if (valid_word(w)) dic.set(w, true);
	}
	if (dic.len() == 0)
	{
		io::printn("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
		return 0;
	}

	// The start word must be three or four letters long
	if (!dic.has_key(START_WORD) || (START_WORD.len != 3 && START_WORD.len != 4)) return 1;
	List{String} wordiffs;
	wordiffs.tinit();
	wordiffs.push(START_WORD);

	List{String} players;
	players.tinit();
	String names = read_line("Space separated list of contestants (leave empty for single player): ").trim();
	if (names.len == 0)
	{
		players.push("User");
	}
	else
	{
		foreach (n : names.tsplit(" "))
		{
			if (n.len == 0) continue;
			String cap = n.to_lower_tcopy();
			char[] mut = (char[])cap.copy(tmem);
			mut[0] = (char)(mut[0] - 'a' + 'A');
			players.push((String)mut);
		}
	}
	io::printfn("\nStarting word: %s", START_WORD);

	for (sz turn = 0;; turn++)
	{
		String name = players[turn % players.len()];
		String prompt = string::tformat("%s (%s): ", name, wordiffs[wordiffs.len() - 1]);
		String word = read_line(prompt).trim().to_lower_tcopy();
		if (is_wordiff(wordiffs.array_view(), word, &dic, true))
		{
			wordiffs.push(word);
		}
		else
		{
			io::printfn("\nGAME OVER %s!", name);
			// valid alternative words in alphabetical order, at most 10 of them
			List{String} found;
			found.tinit();
			dic.@each(; String w, bool v)
			{
				if (!contains(wordiffs.array_view(), w) && is_wordiff(wordiffs.array_view(), w, &dic, false)) found.push(w);
			};
			sort::quicksort(found.array_view(), &compare_strings);
			if (found.len() > 0)
			{
				io::print("You could have used: ");
				sz n = found.len() < 10 ? found.len() : 10;
				for (sz i = 0; i < n; i++)
				{
					if (i > 0) io::print(", ");
					io::print(found[i]);
				}
				io::printn("");
			}
			break;
		}
	}
	return 0;
}

// Byte-wise ordering of two strings, as Go's sort.Strings does.
fn int compare_strings(String a, String b)
{
	usz n = a.len < b.len ? a.len : b.len;
	for (usz i = 0; i < n; i++)
	{
		if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
	}
	if (a.len == b.len) return 0;
	return a.len < b.len ? -1 : 1;
}
