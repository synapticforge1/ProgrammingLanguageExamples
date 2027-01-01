// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class LinkedList<T> {
  value: T;
  next: LinkedList<T> | null;

  constructor(value: T, next: LinkedList<T> | null = null) {
    this.value = value;
    this.next = next;
  }

  insertAfter(searchValue: T, nodeToInsert: LinkedList<T>): void {
    if (this.value == searchValue) {
      nodeToInsert.next = this.next;
      this.next = nodeToInsert;
    } else if (this.next == null) {
      throw new Error("value '" + searchValue + "' not found in linked list.");
    } else {
      this.next.insertAfter(searchValue, nodeToInsert);
    }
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

const list = createLinkedListFromArray<string>(["A", "B"]);
show(list);
list.insertAfter("A", new LinkedList("C"));
show(list);
list.insertAfter("B", new LinkedList("D"));
show(list);
