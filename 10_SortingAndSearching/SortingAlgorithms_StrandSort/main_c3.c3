// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Node
{
	int v;
	Node* next;
}

struct SList
{
	Node* head;
	Node* tail;
}

fn void push(SList* l, Node* e)
{
	if (!l.head) { l.head = e; }
	if (l.tail) { l.tail.next = e; }
	l.tail = e;
}

fn Node* removehead(SList* l)
{
	Node* e = l.head;
	if (e)
	{
		l.head = e.next;
		e.next = null;
	}
	return e;
}

fn void join(SList* a, SList* b)
{
	push(a, b.head);
	a.tail = b.tail;
}

fn void merge(SList* a, SList* b)
{
	SList r;
	while (a.head && b.head)
	{
		push(&r, removehead(a.head.v <= b.head.v ? a : b));
	}
	join(&r, a.head ? a : b);
	*a = r;
	b.head = null;
	b.tail = null;
}

fn void sort(int[] ar)
{
	int len = (int)ar.len;
	Node[] all = mem::new_array(Node, len);
	defer free(all);

	// array to list
	for (int i = 0; i < len; i++)
	{
		all[i].v = ar[i];
		all[i].next = i < len - 1 ? &all[i + 1] : null;
	}

	SList list = { &all[0], &all[len - 1] };
	SList rem;
	SList strand;
	SList res;

	for (Node* e = null; list.head; list = rem)
	{
		rem.head = null;
		rem.tail = null;
		while ((e = removehead(&list)))
		{
			push((!strand.head || e.v >= strand.tail.v) ? &strand : &rem, e);
		}
		merge(&res, &strand);
	}

	// list to array
	for (int i = 0; res.head; i++, res.head = res.head.next)
	{
		ar[i] = res.head.v;
	}
}

fn void show(int[] x)
{
	foreach (i, v : x)
	{
		io::printf("%s%d", i > 0 ? " " : "", v);
	}
	io::printn("");
}

fn void main()
{
	int[10] x = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
	show(&x);
	sort(&x);
	show(&x);
}
