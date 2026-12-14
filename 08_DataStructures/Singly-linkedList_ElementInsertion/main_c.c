// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

struct link {
  struct link *next;
  char data;
};

static void insert_append(struct link *anchor, struct link *newlink) {
  newlink->next = anchor->next;
  anchor->next = newlink;
}

static void show(const struct link *p) {
  for (; p; p = p->next)
    printf("%c%s", p->data, p->next ? " -> " : "\n");
}

static struct link *make(char data) {
  struct link *e = malloc(sizeof *e);
  e->data = data;
  e->next = NULL;
  return e;
}

int main(void) {
  struct link *a = make('A'), *b = make('B'), *c = make('C'), *d = make('D');
  insert_append(a, b);   /* A -> B */
  show(a);
  insert_append(a, c);   /* A -> C -> B */
  show(a);
  insert_append(b, d);   /* A -> C -> B -> D */
  show(a);
  free(a);
  free(b);
  free(c);
  free(d);
  return 0;
}
