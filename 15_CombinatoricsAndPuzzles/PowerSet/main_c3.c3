// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module powerset;
import std::io;
import std::collections::list;

alias Set = List{int};

// Appends "[a, b, c]" to out.
fn void append_set(DString* out, Set* s)
{
	out.append('[');
	foreach (i, e : s)
	{
		if (i > 0) out.append(", ");
		out.appendf("%d", e);
	}
	out.append(']');
}

// Appends "[[], [0], ...]" to out.
fn void append_sets(DString* out, List{Set}* ss)
{
	out.append('[');
	foreach (i, &s : ss)
	{
		if (i > 0) out.append(", ");
		append_set(out, s);
	}
	out.append(']');
}

fn void main()
{
	int[4] s = { 0, 1, 2, 3 };
	List{Set} r;
	r.tinit();
	Set empty;
	empty.tinit();
	r.push(empty);

	foreach (es : s)
	{
		DString line;
		line.tinit();
		append_sets(&line, &r);
		String text = line.str_view();
		io::printf("r: %s", text);
		for (usz k = text.len; k < 55; k++) io::print(" ");
		io::printfn(" e: %d", es);

		sz n = r.len();
		for (sz i = 0; i < n; i++)
		{
			Set u;
			u.tinit();
			foreach (x : r[i]) u.push(x);
			u.push(es);
			r.push(u);
		}
	}

	DString all;
	all.tinit();
	append_sets(&all, &r);
	io::printfn("\npowersetlist([0, 1, 2, 3]) =\n  %s", all.str_view());
}
