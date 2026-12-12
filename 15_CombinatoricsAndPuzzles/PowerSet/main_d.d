// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.algorithm;
import std.array;
import std.conv;
import std.range;
import std.stdio;

auto powerSet(R)(R r)
{
	return
		(1L<<r.length)
		.iota
		.map!(i =>
			r.enumerate
			.filter!(t => (1<<t[0]) & i)
			.map!(t => t[1])
		);
}

// "[0, 1]" style text for one subset.
string show(R)(R subset)
{
	return "[" ~ subset.map!(to!string).join(", ") ~ "]";
}

// "[[], [0], ...]" text for the first n subsets of the power set.
string showSets(R)(R sets, size_t n)
{
	return "[" ~ sets.take(n).map!(a => show(a)).join(", ") ~ "]";
}

void main()
{
	int[] s = [0, 1, 2, 3];
	auto ps = s.powerSet;
	// The subsets come in the order the others print them: element e joins the first 2^e subsets.
	foreach (i, e; s)
		writefln("r: %-55s e: %d", showSets(ps, 1 << i), e);
	writefln("\npowersetlist(%s) =\n  %s", show(s), showSets(ps, ps.length));
}
