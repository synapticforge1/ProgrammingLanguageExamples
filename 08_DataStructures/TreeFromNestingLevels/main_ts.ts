// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file was a placeholder holding the Ackermann C code; replaced with a Tree from nesting levels example.
// Python's pprint (width 9) is reproduced by format().
type Nest = number | Nest[];

// Python's to_tree: returns the index reached and the list built.
function toTree(x: number[], index = 0, depth = 1): [number, Nest[]] {
  const soFar: Nest[] = [];
  while (index < x.length) {
    const thisOne = x[index];
    if (thisOne === depth) {
      soFar.push(thisOne);
    } else if (thisOne > depth) {
      let deeper: Nest[];
      [index, deeper] = toTree(x, index, depth + 1);
      soFar.push(deeper);
    } else {
      index -= 1;
      break;
    }
    index += 1;
  }
  return [index, soFar];
}

function repr(n: Nest): string {
  return typeof n === "number" ? String(n) : "[" + n.map(repr).join(", ") + "]";
}

// pprint's _format with width 9
function format(n: Nest, indent: number, allow: number): string {
  const r = repr(n);
  if (typeof n === "number" || n.length === 0 || r.length <= 9 - indent - allow) return r;
  const items = n.map((e, i) => format(e, indent + 1, i === n.length - 1 ? allow + 1 : 1));
  return "[" + items.join(",\n" + " ".repeat(indent + 1)) + "]";
}

const exercises: number[][] = [
  [],
  [1, 2, 4],
  [3, 1, 3, 1],
  [1, 2, 3, 1],
  [3, 2, 1, 3],
  [3, 3, 3, 1, 1, 3, 3, 3],
];
for (const flat of exercises) {
  const [, nest] = toTree(flat);
  console.log(`${repr(flat)} NESTS TO: ${repr(nest)}`);
  console.log(` OR ${format(nest, 0, 0).replaceAll("\n", "\n    ")}\n`);
}
