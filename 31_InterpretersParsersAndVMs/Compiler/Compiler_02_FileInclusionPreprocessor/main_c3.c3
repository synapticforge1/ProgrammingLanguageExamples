// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes (hand-written scan). Reads argv[1] or rsc/input.txt.
import std::io;
import std::io::file;

fn bool is_space(char c)
{
	return c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == 0x0b || c == 0x0c;
}

fn void main(String[] args)
{
	String infile = args.len > 1 ? args[1] : "rsc/input.txt";
	char[]? data = file::load_temp(infile);
	if (catch data)
	{
		io::eprintn("Error opening input file");
		return;
	}
	String text = (String)data;
	String key = "include(\"";
	sz pos = 0;
	sz s = 1;
	while (s <= text.len)
	{
		sz? rel = text[s..].index_of(key);
		if (catch rel) break;
		sz idx = s + rel;
		s = idx + 1;
		if (!is_space(text[idx - 1])) continue;
		sz j = idx + key.len;
		sz? relk = text[j..].index_of_char('"');
		if (catch relk) break;
		sz k = j + relk;
		if (k == j || k + 2 >= text.len || text[k + 1] != ')' || !is_space(text[k + 2])) continue;
		io::print(text[pos..idx - 1]);
		String name = text[j..k - 1];
		char[]? content = file::load_temp(name);
		if (catch content)
		{
			io::eprintfn("Warning: unable to open %s", name);
			io::print(text[idx..k + 2]);
		}
		else
		{
			io::print((String)content);
			io::print(text[k + 2..k + 2]);
		}
		pos = k + 3;
		s = pos + 1;
	}
	io::print(text[pos..]);
}
