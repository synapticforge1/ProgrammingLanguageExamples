// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

struct link {
  struct link *next;
  int data;
};

static void show(const struct link *p) {
  for (; p; p = p->next)
    printf("%d%s", p->data, p->next ? " -> " : "\n");
}

int main(void) {
  struct link *head = NULL, *tail = NULL;
  for (int n = 1; n <= 3; n++) {
    struct link *e = malloc(sizeof *e);
    e->data = n;
    e->next = NULL;
    if (tail) tail->next = e; else head = e;
    tail = e;
  }
  show(head);
  head->next->data = 20;            /* the data member is mutable */
  show(head);
  struct link *gone = head->next;   /* so is the link: unlink the middle element */
  head->next = gone->next;
  free(gone);
  show(head);
  while (head) {
    struct link *n = head->next;
    free(head);
    head = n;
  }
  return 0;
}
