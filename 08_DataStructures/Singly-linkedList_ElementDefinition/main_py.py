# Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class LinkedList(object):
    """USELESS academic/classroom example of a linked list implemented in Python.
       Don't ever consider using something this crude!  Use the built-in list() type!
    """
    class Node(object):
        def __init__(self, item):
            self.value = item
            self.next = None

    def __init__(self, item=None):
        if item is not None:
            self.head = LinkedList.Node(item)
            self.tail = self.head
        else:
            self.head = None
            self.tail = None

    def append(self, item):
        if not self.head:
            self.head = LinkedList.Node(item)
            self.tail = self.head
        elif self.tail:
            self.tail.next = LinkedList.Node(item)
            self.tail = self.tail.next
        else:
            self.tail = LinkedList.Node(item)

    def __iter__(self):
        cursor = self.head
        while cursor:
            yield cursor.value
            cursor = cursor.next


def show(lst):
    print(" -> ".join(str(v) for v in lst))


lst = LinkedList()
for n in (1, 2, 3):
    lst.append(n)
show(lst)
lst.head.next.value = 20      # the data member is mutable
show(lst)
lst.head.next = lst.head.next.next   # so is the link: unlink the middle element
show(lst)
