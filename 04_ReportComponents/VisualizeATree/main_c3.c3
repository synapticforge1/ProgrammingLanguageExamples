// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

struct Node
{
	int value;
	Node[] kids; // empty for a leaf
}

fn Node leaf(int v) => { .value = v };

fn Node branch(Node... kids)
{
	Node[] copy = mem::new_array(Node, kids.len);
	foreach (i, k : kids) copy[i] = k;
	return { .kids = copy };
}

fn void flat(Node* t)
{
	if (t.kids.len == 0)
	{
		io::printf("%d", t.value);
		return;
	}
	io::printf("(");
	foreach (i, &k : t.kids)
	{
		if (i > 0) io::printf(", ");
		flat(k);
	}
	io::printf(")");
}

// A tuple prints "(", its elements one per line at one column further in, and ")".
fn void tree(Node* t, int indent)
{
	if (t.kids.len == 0)
	{
		io::printf("%d", t.value);
		return;
	}
	io::printf("(");
	foreach (i, &k : t.kids)
	{
		if (i > 0)
		{
			io::printf(",\n");
			for (int s = 0; s < indent + 1; s++) io::printf(" ");
		}
		tree(k, indent + 1);
	}
	io::printf(")");
}

fn void main()
{
	Node t1 = branch(leaf(1), leaf(2), leaf(3), leaf(4), leaf(5), leaf(6), leaf(7), leaf(8));
	Node t2 = branch(leaf(1), branch(branch(leaf(2), leaf(3)), branch(leaf(4), branch(leaf(5), branch(branch(leaf(6), leaf(7)), leaf(8))))));
	Node t3 = branch(branch(branch(branch(leaf(1), leaf(2)), leaf(3)), leaf(4)), leaf(5), leaf(6), leaf(7), leaf(8));
	Node[3] trees = { t1, t2, t3 };
	foreach (&t : trees)
	{
		io::printf("\nTree ");
		flat(t);
		io::printf(" can be pprint'd as:\n");
		tree(t, 0);
		io::printf("\n");
	}
}
