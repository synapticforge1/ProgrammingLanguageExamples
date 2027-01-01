// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class LinkedList<T> {
  value: T;
  next: LinkedList<T> | null;

  constructor(value: T, next: LinkedList<T> | null = null) {
    this.value = value;
    this.next = next;
  }
}

function createLinkedListFromArray<T>(ary: T[]): LinkedList<T> {
  const head = new LinkedList<T>(ary[0]);
  let prev = head;
  for (let i = 1; i < ary.length; i++) {
    const node = new LinkedList<T>(ary[i]);
    prev.next = node;
    prev = node;
  }
  return head;
}

function show<T>(head: LinkedList<T> | null): void {
  const parts: string[] = [];
  for (let p = head; p !== null; p = p.next) parts.push(String(p.value));
  console.log(parts.join(" -> "));
}

const head = createLinkedListFromArray<number>([1, 2, 3]);
show(head);
head.next!.value = 20;          // the data member is mutable
show(head);
head.next = head.next!.next;    // so is the link: unlink the middle element
show(head);
