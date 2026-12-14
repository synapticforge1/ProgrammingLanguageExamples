// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Stack {
  private data: Array<i32> = new Array<i32>();

  push(element: i32): void { this.data.push(element); }
  pop(): i32 { return this.data.pop(); }
  empty(): bool { return this.data.length == 0; }
  peek(): i32 { return this.data[this.data.length - 1]; }
}

const s = new Stack();
console.log("empty: " + s.empty().toString());
for (let i: i32 = 1; i <= 3; i++) {
  s.push(i);
  console.log("push " + i.toString());
}
console.log("empty: " + s.empty().toString());
while (!s.empty()) console.log("pop " + s.pop().toString());
console.log("empty: " + s.empty().toString());
