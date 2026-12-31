// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

fn void main()
{
	char[] data = file::load_temp("rsc/mlijobs.txt")!!;
	String text = (String)data;

	int l_out = 0;
	int maxout = -1;
	String[] maxtime;

	foreach (line : text.tsplit("\n"))
	{
		String[] f = line.tsplit(" ");
		if (f.len < 4) continue;
		if (f[1] == "OUT") { l_out++; } else { l_out--; }
		if (l_out > maxout)
		{
			maxout = l_out;
			maxtime = {};
		}
		if (l_out == maxout)
		{
			String[] grown = mem::talloc_array(String, maxtime.len + 1);
			foreach (i, s : maxtime) grown[i] = s;
			grown[maxtime.len] = f[3];
			maxtime = grown;
		}
	}

	io::printfn("Maximum simultaneous license use is %d at the following times:", maxout);
	foreach (t : maxtime) io::printfn("  %s", t);
}
