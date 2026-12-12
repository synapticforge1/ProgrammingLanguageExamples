// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::map;

fn bool is_space(char c) => c == ' ' || c == '\t' || c == '\r';

fn void main()
{
	String path = "rsc/readings.txt";
	char[] data = file::load_temp(path)!!;
	String text = (String)data;

	int count = 0;
	int invalid = 0;
	int all_good = 0;
	// dates in first-seen order, with how often each occurs
	HashMap{String, int} counts;
	counts.tinit();
	String[] order;
	usz norder = 0;
	order = mem::talloc_array(String, 8192);

	foreach (line : text.tsplit("\n"))
	{
		// the empty piece after a final newline is not a record
		if (line.len == 0) continue;
		count++;
		// 49 whitespace separated fields: the datestamp, then 24 value/flag pairs
		int nf = 0;
		int good = 0;
		String date;
		usz p = 0;
		while (p < line.len)
		{
			while (p < line.len && is_space(line[p])) p++;
			if (p >= line.len) break;
			usz q = p;
			while (q < line.len && !is_space(line[q])) q++;
			String field = line[p:q - p];
			if (nf == 0) date = field;
			if (nf >= 2 && nf % 2 == 0 && field.to_int()!! >= 1) good++;
			nf++;
			p = q;
		}
		if (nf != 49)
		{
			invalid++;
			continue;
		}
		if (good == 24) all_good++;
		if (try c = counts.get(date))
		{
			counts.set(date, c + 1);
		}
		else
		{
			counts.set(date, 1);
			order[norder++] = date;
		}
	}

	io::printfn("File = %s\n\nDuplicated dates:", path);
	for (usz i = 0; i < norder; i++)
	{
		int k = counts.get(order[i])!!;
		if (k > 1) io::printfn("  %s (%d times)", order[i], k);
	}

	io::printfn("\nTotal number of records   : %d", count);
	io::printfn("Number of invalid records : %d (%.2f%%)", invalid, (double)invalid / count * 100.0);
	io::printfn("Number which are all good : %d (%.2f%%)", all_good, (double)all_good / count * 100.0);
}
