// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

struct link {
  struct link *next;
  const char *data;
};

int main(void) {
  struct link nymph = {NULL, "nymph"};
  struct link waltz = {&nymph, "waltz"};
  struct link quick = {&waltz, "quick"};
  struct link vex = {&quick, "vex"};
  struct link fjords = {&vex, "fjords"};
  struct link big = {&fjords, "big"};
  struct link *first = &big;

  struct link *iter;
  for (iter = first; iter != NULL; iter = iter->next) {
    printf("%s%s", iter->data, iter->next ? " -> " : "\n");
  }
  return 0;
}
