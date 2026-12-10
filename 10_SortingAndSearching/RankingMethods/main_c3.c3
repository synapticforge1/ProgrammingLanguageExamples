// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_c.c and main_ts.ts (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Entry
{
	int score;
	String name;
}

const int NUM = 7;

fn void line(String rank, Entry e)
{
	io::printfn("  %3s, [%d, '%s']", rank, e.score, e.name);
}

fn void ordinal_ranking(Entry[] list)
{
	io::printn("\noRank:");
	foreach (i, e : list) line(string::tformat("%d", i + 1), e);
}

fn void standard_ranking(Entry[] list)
{
	io::printn("\nscRank:");
	int j = 1;
	foreach (i, e : list)
	{
		line(string::tformat("%d", j), e);
		if (i + 1 < list.len && list[i + 1].score < e.score) j = (int)i + 2;
	}
}

fn void dense_ranking(Entry[] list)
{
	io::printn("\ndRank:");
	int j = 1;
	foreach (i, e : list)
	{
		line(string::tformat("%d", j), e);
		if (i + 1 < list.len && list[i + 1].score < e.score) j++;
	}
}

fn void modified_ranking(Entry[] list)
{
	io::printn("\nmcRank:");
	int n = 0;
	int len = (int)list.len;
	while (n < len)
	{
		int end = n;
		while (end + 1 < len && list[end + 1].score == list[n].score) end++;
		for (int k = n; k <= end; k++) line(string::tformat("%d", end + 1), list[k]);
		n = end + 1;
	}
}

fn void fractional_ranking(Entry[] list)
{
	io::printn("\nfRank:");
	int n = 0;
	int len = (int)list.len;
	while (n < len)
	{
		int end = n;
		while (end + 1 < len && list[end + 1].score == list[n].score) end++;
		double mean = (double)(n + end) / 2.0 + 1.0;
		for (int k = n; k <= end; k++) line(string::tformat("%.1f", mean), list[k]);
		n = end + 1;
	}
}

fn void main()
{
	Entry[NUM] list = {
		{ 44, "Solomon" }, { 42, "Jason" }, { 42, "Errol" }, { 41, "Garry" },
		{ 41, "Bernard" }, { 41, "Barry" }, { 39, "Stephen" }
	};

	io::printn("\nScores to be ranked (best first):");
	foreach (e : list) io::printfn("        %d %s", e.score, e.name);

	standard_ranking(&list);
	modified_ranking(&list);
	dense_ranking(&list);
	ordinal_ranking(&list);
	fractional_ranking(&list);
}
