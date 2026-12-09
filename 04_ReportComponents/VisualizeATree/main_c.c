// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Adapted from the Rosetta Code C solution (GFDL 1.3): its stem list now carries the indent, and the tree is the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

typedef struct stem_t *stem;
struct stem_t { const char *str; stem next; };

struct node { int value; int n; const struct node *kids; };

#define L(x) {x, 0, 0}
#define T(...) {0, sizeof((struct node[]){__VA_ARGS__}) / sizeof(struct node), (struct node[]){__VA_ARGS__}}

static const struct node t1 = T(L(1), L(2), L(3), L(4), L(5), L(6), L(7), L(8));
static const struct node t2 = T(L(1), T(T(L(2), L(3)), T(L(4), T(L(5), T(T(L(6), L(7)), L(8))))));
static const struct node t3 = T(T(T(T(L(1), L(2)), L(3)), L(4)), L(5), L(6), L(7), L(8));

static void flat(const struct node *t)
{
	if (!t->n) { printf("%d", t->value); return; }
	putchar('(');
	for (int i = 0; i < t->n; i++) {
		if (i) printf(", ");
		flat(&t->kids[i]);
	}
	putchar(')');
}

static void tree(const struct node *t, stem head)
{
	struct stem_t col = {" ", 0}, *tail, *s;

	if (!t->n) { printf("%d", t->value); return; }

	for (tail = head; tail && tail->next; tail = tail->next) ;
	if (tail) tail->next = &col;
	else      head = &col;

	putchar('(');
	for (int i = 0; i < t->n; i++) {
		if (i) {
			printf(",\n");
			for (s = head; s; s = s->next) printf("%s", s->str);
		}
		tree(&t->kids[i], head);
	}
	putchar(')');

	if (tail) tail->next = 0;
}

int main(void)
{
	const struct node *trees[] = {&t1, &t2, &t3};
	for (int i = 0; i < 3; i++) {
		printf("\nTree ");
		flat(trees[i]);
		printf(" can be pprint'd as:\n");
		tree(trees[i], 0);
		putchar('\n');
	}
	return 0;
}
