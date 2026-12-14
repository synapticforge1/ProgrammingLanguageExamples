// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class LinkedList<T> {
  value: T;
  next: LinkedList<T> | null;
  constructor(value: T, next: LinkedList<T> | null = null) {
    this.value = value;
    this.next = next;
  }
}

const head = new LinkedList<string>("big",
  new LinkedList<string>("fjords",
    new LinkedList<string>("vex",
      new LinkedList<string>("quick",
        new LinkedList<string>("waltz", new LinkedList<string>("nymph"))))));

function show(head: LinkedList<string>): void {
  let s = head.value;
  let p = head.next;
  while (p !== null) {
    s += " -> " + p.value;
    p = p.next;
  }
  console.log(s);
}

show(head);
