// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
#include <stdio.h>
#include <string.h>

typedef struct node_t {
	struct node_t *left, *right;
	int freq;
	char c;
	char key; /* first symbol of the subtree: the tie-break */
} *node;

struct node_t pool[256] = {{0}};
node qqq[255], *q = qqq - 1;
int n_nodes = 0, qend = 1;
char *code[128] = {0}, buf[1024];
int freq[128] = {0};

node new_node(int freq, char c, node a, node b)
{
	node n = pool + n_nodes++;
	if (freq) n->c = c, n->freq = freq, n->key = c;
	else {
		n->left = a, n->right = b;
		n->freq = a->freq + b->freq;
		n->key = a->key;
	}
	return n;
}

int less(node a, node b)
{
	return a->freq < b->freq || (a->freq == b->freq && a->key < b->key);
}

/* priority queue */
void qinsert(node n)
{
	int j, i = qend++;
	while ((j = i / 2)) {
		if (!less(n, q[j])) break;
		q[i] = q[j], i = j;
	}
	q[i] = n;
}

node qremove()
{
	int i = 1, l;
	node n = q[1], last;

	if (qend < 2) return 0;
	qend--;
	last = q[qend];
	while ((l = i * 2) < qend) {
		if (l + 1 < qend && less(q[l + 1], q[l])) l++;
		if (!less(q[l], last)) break;
		q[i] = q[l], i = l;
	}
	q[i] = last;
	return n;
}

/* walk the tree and put 0s and 1s */
void build_code(node n, char *s, int len)
{
	static char *out = buf;
	if (n->c) {
		s[len] = 0;
		strcpy(out, s);
		code[n->c] = out;
		out += len + 1;
		return;
	}

	s[len] = '0'; build_code(n->left,  s, len + 1);
	s[len] = '1'; build_code(n->right, s, len + 1);
}

void init(const char *s)
{
	int i;
	char c[16];

	while (*s) freq[(int)*s++]++;

	for (i = 0; i < 128; i++)
		if (freq[i]) qinsert(new_node(freq[i], i, 0, 0));

	while (qend > 2) {
		node lo = qremove();
		node hi = qremove();
		qinsert(new_node(0, 0, lo, hi));
	}

	build_code(q[1], c, 0);
}

int main(void)
{
	int i, len;
	const char *str = "this is an example for huffman encoding";

	init(str);
	printf("Symbol\tWeight\tHuffman Code\n");
	for (len = 1; len < 16; len++)
		for (i = 0; i < 128; i++)
			if (code[i] && (int)strlen(code[i]) == len)
				printf("%c\t\t%d\t\t%s\n", i, freq[i], code[i]);

	return 0;
}
