// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>

template<typename T> struct link
{
  link* next;
  T data;
  link(T a_data, link* a_next = 0): next(a_next), data(a_data) {}
};

template<typename T> void insert_after(link<T>* list_node, link<T>* new_node)
{
  new_node->next = list_node->next;
  list_node->next = new_node;
}

template<typename T> void show(const link<T>* p)
{
  for (; p; p = p->next)
    std::cout << p->data << (p->next ? " -> " : "\n");
}

int main()
{
  link<char>* a = new link<char>('A', new link<char>('B'));
  link<char>* b = a->next;
  show(a);
  insert_after(a, new link<char>('C'));
  show(a);
  insert_after(b, new link<char>('D'));
  show(a);
  while (a)
  {
    link<char>* tmp = a;
    a = a->next;
    delete tmp;
  }
  return 0;
}
