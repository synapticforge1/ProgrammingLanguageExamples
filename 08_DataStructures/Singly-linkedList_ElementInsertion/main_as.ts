// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class LinkedList<T> {
  value: T;
  next: LinkedList<T> | null;
  constructor(value: T, next: LinkedList<T> | null = null) {
    this.value = value;
    this.next = next;
  }
}

function insertAfter<T>(prev: LinkedList<T>, node: LinkedList<T>): void {
  node.next = prev.next;
  prev.next = node;
}

function show(head: LinkedList<string>): void {
  let s = head.value;
  let p = head.next;
  while (p !== null) {
    s += " -> " + p.value;
    p = p.next;
  }
  console.log(s);
}

const b = new LinkedList<string>("B");
const a = new LinkedList<string>("A", b);
show(a);
insertAfter(a, new LinkedList<string>("C"));
show(a);
insertAfter(b, new LinkedList<string>("D"));
show(a);
