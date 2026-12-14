// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// An element is either an integer or a string (the shared data mixes both).
class Item {
  constructor(public isStr: bool, public n: i32, public s: string) {}
}

function num(n: i32): Item { return new Item(false, n, ""); }
function str(s: string): Item { return new Item(true, 0, s); }

function same(a: Item, b: Item): bool {
  if (a.isStr != b.isStr) return false;
  return a.isStr ? a.s == b.s : a.n == b.n;
}

// Keep the first occurrence of each element, in order.
function unique(items: Item[]): Item[] {
  const result: Item[] = [];
  for (let i = 0; i < items.length; i++) {
    let seen = false;
    for (let j = 0; j < result.length; j++) {
      if (same(result[j], items[i])) {
        seen = true;
        break;
      }
    }
    if (!seen) result.push(items[i]);
  }
  return result;
}

const items: Item[] = [num(1), num(2), num(3), str("a"), str("b"), str("c"),
                       num(2), num(3), num(4), str("b"), str("c"), str("d")];
const uniq = unique(items);
const parts: string[] = [];
for (let i = 0; i < uniq.length; i++) {
  parts.push(uniq[i].isStr ? "'" + uniq[i].s + "'" : uniq[i].n.toString());
}
console.log("[" + parts.join(", ") + "]");
