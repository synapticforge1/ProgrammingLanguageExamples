// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class LinkedList<T> {
  value: T;
  next: LinkedList<T> | null;
  constructor(value: T, next: LinkedList<T> | null = null) {
    this.value = value;
    this.next = next;
  }
}

function show(head: LinkedList<i32>): void {
  let s = head.value.toString();
  let p = head.next;
  while (p !== null) {
    s += " -> " + p.value.toString();
    p = p.next;
  }
  console.log(s);
}

const head = new LinkedList<i32>(1, new LinkedList<i32>(2, new LinkedList<i32>(3)));
show(head);
head.next!.value = 20;          // the data member is mutable
show(head);
head.next = head.next!.next;    // so is the link: unlink the middle element
show(head);
