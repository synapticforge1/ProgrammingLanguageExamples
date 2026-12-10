// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module outline;

import std::io;
import std::collections::list;

struct Node
{
	String text;
	int level;
	int parent;
}

struct Outline
{
	List{Node} nodes;
	String indent;
	String error;
}

// like the Python split_line: all-blank lines give (line, " ")
fn void split_line(String line, String* blank, String* content)
{
	foreach (i, ch : line)
	{
		if (ch != ' ' && ch != '\t')
		{
			*blank = line[:i];
			*content = line[i..];
			return;
		}
	}
	*blank = line;
	*content = " ";
}

fn bool contains_char(String s, char c)
{
	foreach (ch : s) if (ch == c) return true;
	return false;
}

fn Outline parse(String text)
{
	Outline o;
	o.indent = "    ";
	String[] lines = text.split(mem, "\n");
	foreach (l : lines)
	{
		String blank;
		String content;
		split_line(l, &blank, &content);
		if (blank.len > 0)
		{
			o.indent = blank;
			break;
		}
	}
	if (contains_char(o.indent, ' ') && contains_char(o.indent, '\t'))
	{
		o.error = "Mixed tabs and spaces are not allowed";
		return o;
	}
	o.nodes.push({ "", 0, -1 });
	int parent = 0;
	int prev = 0;
	foreach (i, l : lines)
	{
		String blank;
		String content;
		split_line(l, &blank, &content);
		int cur = (int)(blank.len / o.indent.len);
		if (cur * o.indent.len != blank.len)
		{
			o.error = string::format(mem, "Invalid indentation on line %d", i);
			return o;
		}
		if (cur > prev)
		{
			parent = (int)i;
		}
		else if (cur < prev)
		{
			parent = -1;
			for (int k = (int)o.nodes.len() - 1; k >= 0; k--)
			{
				if (o.nodes[k].level == cur)
				{
					parent = k;
					break;
				}
			}
		}
		prev = cur;
		o.nodes.push({ content, cur + 1, parent });
	}
	return o;
}

// byte-wise comparison: negative, zero or positive
fn int compare(String a, String b)
{
	usz n = a.len < b.len ? a.len : b.len;
	for (usz i = 0; i < n; i++)
	{
		if (a[i] != b[i]) return (int)a[i] - (int)b[i];
	}
	return (int)a.len - (int)b.len;
}

// mode: 0 as given, 1 ascending, 2 descending
fn void render(Outline* o, int n, int mode, DString* sb)
{
	for (int i = 0; i < o.nodes[n].level; i++) sb.append(o.indent);
	sb.append(o.nodes[n].text);
	sb.append_char('\n');
	List{int} kids;
	foreach (i, c : o.nodes)
	{
		if (c.parent == n) kids.push((int)i);
	}
	// insertion sort keeps equal keys in their original order
	if (mode != 0)
	{
		for (sz i = 1; i < kids.len(); i++)
		{
			sz j = i;
			while (j > 0)
			{
				int c = compare(o.nodes[kids[j - 1]].text, o.nodes[kids[j]].text);
				bool out_of_order = mode == 1 ? c > 0 : c < 0;
				if (!out_of_order) break;
				int tmp = kids[j - 1];
				kids[j - 1] = kids[j];
				kids[j] = tmp;
				j--;
			}
		}
	}
	foreach (k : kids) render(o, k, mode, sb);
}

fn String str(Outline* o, int mode)
{
	DString sb;
	sb.init(mem);
	render(o, 0, mode, &sb);
	return sb.str_view();
}

fn int main()
{
	Outline spaces = parse("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
	Outline tabs = parse("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon");
	io::printfn("Given the text containing spaces: %s", str(&spaces, 0));
	io::printfn("The ascending sorted text is: %s", str(&spaces, 1));
	io::printfn("The descending sorted text is: %s", str(&spaces, 2));
	io::printfn("Given the text containing tabs: %s", str(&tabs, 0));
	io::printfn("The ascending sorted text is: %s", str(&tabs, 1));
	io::printfn("The descending sorted text is: %s", str(&tabs, 2));

	io::printn("Trying to parse the first bad outline:");
	Outline bad1 = parse("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu");
	if (bad1.error.len > 0) io::printfn("Error: %s", bad1.error);
	io::printn("Trying to parse the second bad outline:");
	Outline bad2 = parse("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
	if (bad2.error.len > 0) io::printfn("Error: %s", bad2.error);
	return 0;
}
