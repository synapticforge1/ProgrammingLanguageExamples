// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
import std::io;

struct Node
{
	Node* left;
	Node* right;
	int freq;
	char c;
	char key; // first symbol of the subtree: the tie-break
}

Node[256] pool;
Node*[256] qqq;
int n_nodes = 0;
int qend = 1;           // the queue uses qqq[1 .. qend - 1]
char[64][128] code;     // zero-terminated code strings
int[128] freq;

fn Node* new_node(int f, char c, Node* a, Node* b)
{
	Node* n = &pool[n_nodes++];
	if (f != 0)
	{
		n.c = c;
		n.freq = f;
		n.key = c;
	}
	else
	{
		n.left = a;
		n.right = b;
		n.freq = a.freq + b.freq;
		n.key = a.key;
	}
	return n;
}

fn bool less(Node* a, Node* b)
{
	return a.freq < b.freq || (a.freq == b.freq && a.key < b.key);
}

// priority queue
fn void qinsert(Node* n)
{
	int i = qend++;
	while (i / 2 != 0)
	{
		int j = i / 2;
		if (!less(n, qqq[j])) break;
		qqq[i] = qqq[j];
		i = j;
	}
	qqq[i] = n;
}

fn Node* qremove()
{
	int i = 1;
	Node* n = qqq[1];
	qend--;
	Node* last = qqq[qend];
	while (i * 2 < qend)
	{
		int l = i * 2;
		if (l + 1 < qend && less(qqq[l + 1], qqq[l])) l++;
		if (!less(qqq[l], last)) break;
		qqq[i] = qqq[l];
		i = l;
	}
	qqq[i] = last;
	return n;
}

// walk the tree and put 0s and 1s
fn void build_code(Node* n, char[] s, int len)
{
	if (n.c != 0)
	{
		s[len] = 0;
		for (int k = 0; k <= len; k++) code[n.c][k] = s[k];
		return;
	}
	s[len] = '0';
	build_code(n.left, s, len + 1);
	s[len] = '1';
	build_code(n.right, s, len + 1);
}

fn int code_len(int sym)
{
	int k = 0;
	while (code[sym][k] != 0) k++;
	return k;
}

fn void main()
{
	String text = "this is an example for huffman encoding";
	foreach (ch : text) freq[ch]++;

	for (int i = 0; i < 128; i++)
	{
		if (freq[i] != 0) qinsert(new_node(freq[i], (char)i, null, null));
	}
	while (qend > 2)
	{
		Node* lo = qremove();
		Node* hi = qremove();
		qinsert(new_node(0, 0, lo, hi));
	}
	char[16] s;
	build_code(qqq[1], &s, 0);

	// shortest code first, then by symbol
	io::printn("Symbol\tWeight\tHuffman Code");
	for (int len = 1; len < 16; len++)
	{
		for (int i = 0; i < 128; i++)
		{
			if (freq[i] != 0 && code_len(i) == len)
			{
				io::printfn("%c\t\t%d\t\t%s", i, freq[i], (ZString)&code[i]);
			}
		}
	}
}
