// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

fn void subleq(int[] code)
{
	int ip = 0;
	while (ip >= 0)
	{
		int next_ip = ip + 3;
		int a = code[ip];
		int b = code[ip + 1];
		int c = code[ip + 2];
		if (a == -1)
		{
			char? ch = io::stdin().read_byte();
			code[b] = ch ?? -1;
		}
		else if (b == -1)
		{
			io::printf("%c", (char)code[a]);
		}
		else
		{
			code[b] -= code[a];
			if (code[b] <= 0)
			{
				next_ip = c;
			}
		}
		ip = next_ip;
	}
}

fn void main()
{
	// rsc/subleqCode.txt: the number of words, then the words
	String text = (String)file::load_temp("rsc/subleqCode.txt")!!;
	int[] code = mem::talloc_array(int, 64);
	usz n = 0;
	bool first = true;
	foreach (line : text.tsplit("\n")) foreach (word : line.tsplit(" "))
	{
		String w = word.trim();
		if (w.len == 0) continue;
		if (first) { first = false; continue; }
		code[n++] = w.to_int()!!;
	}
	subleq(code[:n]);
}
