// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Rep
{
	String key;
	String val;
}

// Two-letter keys come first so "ch" is found before "c" (same order as main_py.py).
const Rep[] REP = {
	{"ch", "χ"}, {"th", "θ"}, {"ps", "ψ"}, {"ph", "φ"}, {"Ch", "Χ"}, {"Th", "Θ"}, {"Ps", "Ψ"}, {"Ph", "Φ"},
	{"ee", "η"}, {"ck", "κ"}, {"rh", "ρ"}, {"kh", "χ"}, {"Kh", "Χ"}, {"oo", "ω"},
	{"a", "α"}, {"b", "β"}, {"c", "κ"}, {"d", "δ"}, {"e", "ε"}, {"f", "φ"}, {"g", "γ"}, {"h", "η"}, {"i", "ι"},
	{"j", "ι"}, {"k", "κ"}, {"l", "λ"}, {"m", "μ"}, {"n", "ν"}, {"o", "ο"}, {"p", "π"}, {"q", "κ"}, {"r", "ρ"},
	{"s", "σ"}, {"t", "τ"}, {"u", "υ"}, {"v", "β"}, {"w", "ω"}, {"x", "ξ"}, {"y", "υ"}, {"z", "ζ"},
	{"D", "Δ"}, {"F", "Φ"}, {"G", "Γ"}, {"J", "Ι"}, {"L", "Λ"}, {"P", "Π"}, {"Q", "Κ"}, {"R", "Ρ"}, {"S", "Σ"},
	{"Y", "Υ"}, {"W", "Ω"}, {"X", "Ξ"}, {"A", "Α"}, {"B", "Β"}, {"C", "Κ"}, {"E", "Ε"}, {"H", "Η"}, {"I", "Ι"},
	{"K", "Κ"}, {"M", "Μ"}, {"N", "Ν"}, {"O", "Ο"}, {"T", "Τ"}, {"U", "Υ"}, {"V", "Β"}, {"Z", "Ζ"},
};

fn bool is_letter(char c)
{
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
}

fn void main()
{
	String english = "I was looking at some rhododendrons in my back garden,\n"
		"dressed in my khaki shorts, when the telephone rang.\n"
		"As I answered it, I cheerfully glimpsed that the July sun\n"
		"caused a fragment of black pine wax to ooze on the velvet quilt\n"
		"laying in my patio.";

	usz pos = 0;
	while (pos < english.len)
	{
		bool hit = false;
		foreach (r : REP)
		{
			if (pos + r.key.len <= english.len && english[pos:r.key.len] == r.key)
			{
				// a final s (not followed by a letter) becomes the final sigma
				bool next_is_letter = pos + 1 < english.len && is_letter(english[pos + 1]);
				if (r.key == "s" && !next_is_letter)
				{
					io::print("ς");
				}
				else
				{
					io::print(r.val);
				}
				pos += r.key.len;
				hit = true;
				break;
			}
		}
		if (!hit)
		{
			io::printf("%c", english[pos]);
			pos++;
		}
	}
	io::printn("");
}
