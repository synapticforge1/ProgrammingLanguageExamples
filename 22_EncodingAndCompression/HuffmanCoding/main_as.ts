// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
class Node {
  symbol: i32 = 0;      // character code of a leaf; the first symbol of the subtree for an inner node (the tie-break)
  weight: i32 = 0;
  code: string = "";
  left: Node | null = null;
  right: Node | null = null;
}

function leaf(symbol: i32, weight: i32): Node {
  const n = new Node();
  n.symbol = symbol;
  n.weight = weight;
  return n;
}

function parent(left: Node, right: Node): Node {
  const n = new Node();
  n.weight = left.weight + right.weight;
  n.symbol = left.symbol;
  n.left = left;
  n.right = right;
  return n;
}

// the queue is a plain array; the least node (lowest weight, then lowest symbol) is removed by a scan
function dequeue(queue: Node[]): Node {
  let best = 0;
  for (let i = 1; i < queue.length; i++) {
    const a = queue[i];
    const b = queue[best];
    if (a.weight < b.weight || (a.weight == b.weight && a.symbol < b.symbol)) best = i;
  }
  const result = queue[best];
  queue[best] = queue[queue.length - 1];
  queue.pop();
  return result;
}

function generateCodes(node: Node, code: string, result: Node[]): void {
  if (node.left === null && node.right === null) {
    node.code = code;
    result.push(node);
    return;
  }
  generateCodes(node.left!, code + "0", result);
  generateCodes(node.right!, code + "1", result);
}

function encode(freq: i32[]): Node[] {
  const queue: Node[] = [];
  for (let c = 0; c < freq.length; c++) {
    if (freq[c] > 0) queue.push(leaf(c, freq[c]));
  }

  while (queue.length > 1) {
    const left = dequeue(queue);
    const right = dequeue(queue);
    queue.push(parent(left, right));
  }

  const result: Node[] = [];
  generateCodes(queue[0], "", result);
  result.sort((a: Node, b: Node): i32 => {
    if (a.code.length != b.code.length) return a.code.length - b.code.length;
    return a.symbol - b.symbol;
  });
  return result;
}

function main(): void {
  const txt = "this is an example for huffman encoding";
  const freq: i32[] = [];
  for (let i = 0; i < 256; i++) freq.push(0);
  for (let i = 0; i < txt.length; i++) {
    freq[txt.charCodeAt(i)]++;
  }

  const huff = encode(freq);
  console.log("Symbol\tWeight\tHuffman Code");
  for (let i = 0; i < huff.length; i++) {
    const node = huff[i];
    console.log(String.fromCharCode(node.symbol) + "\t\t" + freq[node.symbol].toString() + "\t\t" + node.code);
  }
}

main();
