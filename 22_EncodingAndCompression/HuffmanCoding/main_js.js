// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
class node {
   constructor(freq, char, left, right, key) {
      this.left = left;
      this.right = right;
      this.freq = freq;
      this.c = char;
      this.key = key; // first symbol of the subtree: the tie-break
   }
}

const nodes = [];
const code = {};

function new_node(left, right) {
   return new node(left.freq + right.freq, -1, left, right, left.key);
}

// the queue is kept sorted with the lightest node (then the lowest symbol) last
function qinsert(n) {
   nodes.push(n);
   nodes.sort(compareFunction);
}

function qremove() {
   return nodes.pop();
}

function compareFunction(a, b) {
   return b.freq !== a.freq ? b.freq - a.freq : b.key - a.key;
}

function build_code(n, codeString) {
   if (n.c != -1) {
      code[n.c] = codeString;
      return;
   }
   /* Left Branch */
   build_code(n.left, codeString + "0");
   /* Right Branch */
   build_code(n.right, codeString + "1");
}

function init(string) {
   const freq = [];

   for (let i = 0; i < string.length; i++) {
      const c = string.charCodeAt(i);
      freq[c] = (freq[c] || 0) + 1;
   }

   for (let i = 0; i < freq.length; i++) {
      if (freq[i] > 0) {
         qinsert(new node(freq[i], i, null, null, i));
      }
   }

   while (nodes.length > 1) {
      const lo = qremove();
      const hi = qremove();
      qinsert(new_node(lo, hi));
   }

   build_code(nodes[0], "");
   return freq;
}

const string = "this is an example for huffman encoding";
const freq = init(string);

// shortest code first, then by symbol
const symbols = Object.keys(code).map(Number);
symbols.sort((a, b) => code[a].length - code[b].length || a - b);

console.log("Symbol\tWeight\tHuffman Code");
for (const s of symbols) {
   console.log(String.fromCharCode(s) + "\t\t" + freq[s] + "\t\t" + code[s]);
}
