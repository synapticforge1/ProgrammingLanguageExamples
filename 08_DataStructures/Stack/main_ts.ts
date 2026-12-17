// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file was a placeholder holding the Ackermann C code; replaced with a Stack example.
class Stack<T> {
  private data: T[] = [];

  push(element: T): void { this.data.push(element); }
  pop(): T | undefined { return this.data.pop(); }
  empty(): boolean { return this.data.length === 0; }
  peek(): T | undefined { return this.data[this.data.length - 1]; }
}

const s = new Stack<number>();
console.log("empty: " + s.empty());
for (let i = 1; i <= 3; i++) {
  s.push(i);
  console.log("push " + i);
}
console.log("empty: " + s.empty());
while (!s.empty()) console.log("pop " + s.pop());
console.log("empty: " + s.empty());
