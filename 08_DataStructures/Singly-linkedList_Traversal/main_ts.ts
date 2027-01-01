// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class LinkedList<T> {
  value: T;
  next: LinkedList<T> | null;

  constructor(value: T, next: LinkedList<T> | null = null) {
    this.value = value;
    this.next = next;
  }

  traverse(func: (node: LinkedList<T>) => void): void {
    func(this);
    if (this.next !== null) this.next.traverse(func);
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

const head = createLinkedListFromArray<string>(["big", "fjords", "vex", "quick", "waltz", "nymph"]);
const parts: string[] = [];
head.traverse((node) => parts.push(node.value));
console.log(parts.join(" -> "));
