// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>

struct link
{
  link* next;
  int data;
  link(int a_data, link* a_next = 0): next(a_next), data(a_data) {}
};

static void show(const link* p)
{
  for (; p; p = p->next)
    std::cout << p->data << (p->next ? " -> " : "\n");
}

int main()
{
  link* small = new link(1, new link(2, new link(3)));
  show(small);
  small->next->data = 20;            // the data member is mutable
  show(small);
  link* gone = small->next;          // so is the link: unlink the middle element
  small->next = gone->next;
  delete gone;
  show(small);
  while (small) {
    link* n = small->next;
    delete small;
    small = n;
  }
  return 0;
}
