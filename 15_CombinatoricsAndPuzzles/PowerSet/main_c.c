// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for fixed input and the shared subset order. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

struct node {
	char *s;
	struct node* prev;
};

// The subsets, each as text like "[0, 2]", in the order they are produced.
static char found[16][64];
static int nfound = 0;

void powerset(char **v, int n, struct node *up)
{
	struct node me;

	if (!n) {
		char *p = found[nfound++];
		*p++ = '[';
		const char *sep = "";
		while (up) {
			p += sprintf(p, "%s%s", sep, up->s);
			sep = ", ";
			up = up->prev;
		}
		*p++ = ']';
		*p = 0;
	} else {
		me.s = *v;
		me.prev = up;
		powerset(v + 1, n - 1, up);
		powerset(v + 1, n - 1, &me);
	}
}

// Writes "[[], [0], ...]" for the first n subsets into out.
static void repr(char *out, int n)
{
	strcpy(out, "[");
	for (int i = 0; i < n; i++) {
		if (i) strcat(out, ", ");
		strcat(out, found[i]);
	}
	strcat(out, "]");
}

int main(void)
{
	// Taken in reverse, the recursion yields the subsets with element 0 varying fastest.
	char *argv[] = {"3", "2", "1", "0"};
	powerset(argv, 4, 0);

	char buf[1024];
	for (int e = 0; e < 4; e++) {
		repr(buf, 1 << e);
		printf("r: %-55s e: %d\n", buf, e);
	}
	repr(buf, nfound);
	printf("\npowersetlist([0, 1, 2, 3]) =\n  %s\n", buf);
	return 0;
}
