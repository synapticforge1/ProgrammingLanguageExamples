// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// nest form: [name, children]; indent form: an array of [depth, name]
function toIndent(node, depth = 0, flat = []) {
  flat.push([depth, node[0]]);
  for (const child of node[1]) toIndent(child, depth + 1, flat);
  return flat;
}

// Consumes the items at this depth from pos.i on, adding them (and their descendants) to children.
function toNest(flat, pos, depth, children) {
  while (pos.i < flat.length && flat[pos.i][0] === depth) {
    const kids = [];
    children.push([flat[pos.i][1], kids]);
    pos.i++;
    toNest(flat, pos, depth + 1, kids);
  }
}

// Python repr of a nest node: ('name', [child, ...])
const repr = (n) => `('${n[0]}', ${reprList(n[1])})`;
const reprList = (kids) => '[' + kids.map(repr).join(', ') + ']';

// pprint with width 25: break what does not fit
function pp(n, indent, allow) {
  const r = repr(n);
  if (r.length <= 25 - indent - allow) return r;
  return `('${n[0]}',\n` + ' '.repeat(indent + 1) + ppList(n[1], indent + 1, allow + 1) + ')';
}

function ppList(kids, indent, allow) {
  const r = reprList(kids);
  if (r.length <= 25 - indent - allow) return r;
  const parts = kids.map((k, i) => pp(k, indent + 1, i === kids.length - 1 ? allow + 1 : 1));
  return '[' + parts.join(',\n' + ' '.repeat(indent + 1)) + ']';
}

function ppIndent(flat) {
  const items = flat.map(([d, name]) => `(${d}, '${name}')`);
  const one = '[' + items.join(', ') + ']';
  return one.length <= 25 ? one : '[' + items.join(',\n ') + ']';
}

console.log('Start Nest format:');
const nest = ['RosettaCode', [['rocks', [['code', []], ['comparison', []], ['wiki', []]]],
                              ['mocks', [['trolling', []]]]]];
console.log(pp(nest, 0, 0));

console.log('\n... To Indent format:');
const asInd = toIndent(nest);
console.log(ppIndent(asInd));

console.log('\n... To Nest format:');
const kids = [];
toNest(asInd, { i: 1 }, 1, kids);
const asNest = [asInd[0][1], kids];
console.log(pp(asNest, 0, 0));

if (JSON.stringify(nest) !== JSON.stringify(asNest)) console.log('Whoops round-trip issues');
