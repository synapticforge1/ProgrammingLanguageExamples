// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.

class HuffmanTree {
    public int frequency;   // the frequency of this tree
    public char key;        // first symbol of this tree: the tie-break
    public char value;      // the character a leaf represents
    public bool is_leaf;
    public HuffmanTree? left;
    public HuffmanTree? right;

    public HuffmanTree.leaf(int freq, char val) {
        frequency = freq;
        key = val;
        value = val;
        is_leaf = true;
    }

    public HuffmanTree.node(HuffmanTree l, HuffmanTree r) {
        frequency = l.frequency + r.frequency;
        key = l.key;
        left = l;
        right = r;
        is_leaf = false;
    }

    // compares on the frequency, then on the first symbol
    public int compare_to(HuffmanTree tree) {
        if (frequency != tree.frequency) return frequency - tree.frequency;
        return (int) key - (int) tree.key;
    }
}

struct Row {
    char sym;
    int weight;
    string code;
}

// a queue of trees: poll() removes and returns the least tree
class TreeQueue {
    private HuffmanTree[] items = {};

    public int size { get { return items.length; } }

    public void offer(HuffmanTree t) {
        items += t;
    }

    public HuffmanTree poll() {
        int best = 0;
        for (int i = 1; i < items.length; i++) {
            if (items[i].compare_to(items[best]) < 0) best = i;
        }
        HuffmanTree result = items[best];
        items[best] = items[items.length - 1];
        items.resize(items.length - 1);
        return result;
    }
}

class CodeTable {
    private Row[] items = {};

    public Row[] rows { get { return items; } }

    public void add(Row r) {
        items += r;
    }
}

void collect_codes(HuffmanTree tree, string prefix, CodeTable table) {
    if (tree.is_leaf) {
        // record character, frequency, and code for this leaf (which is just the prefix)
        table.add(Row() { sym = tree.value, weight = tree.frequency, code = prefix });
    } else {
        collect_codes(tree.left, prefix + "0", table);
        collect_codes(tree.right, prefix + "1", table);
    }
}

void main() {
    string test = "this is an example for huffman encoding";

    // read each character and record the frequencies
    int[] char_freqs = new int[256];
    for (int i = 0; i < test.length; i++) {
        char_freqs[(uchar) test[i]]++;
    }

    // build tree
    var trees = new TreeQueue();
    for (int i = 0; i < char_freqs.length; i++) {
        if (char_freqs[i] > 0) trees.offer(new HuffmanTree.leaf(char_freqs[i], (char) i));
    }
    while (trees.size > 1) {
        // two trees with least frequency
        HuffmanTree a = trees.poll();
        HuffmanTree b = trees.poll();
        // put into new node and re-insert into queue
        trees.offer(new HuffmanTree.node(a, b));
    }
    HuffmanTree tree = trees.poll();

    // collect the codes, shortest first, then by symbol (insertion sort)
    var codes = new CodeTable();
    collect_codes(tree, "", codes);
    Row[] table = codes.rows;
    for (int i = 1; i < table.length; i++) {
        Row x = table[i];
        int j = i - 1;
        while (j >= 0 && (table[j].code.length > x.code.length
               || (table[j].code.length == x.code.length && table[j].sym > x.sym))) {
            table[j + 1] = table[j];
            j--;
        }
        table[j + 1] = x;
    }

    print("Symbol\tWeight\tHuffman Code\n");
    foreach (Row r in table) {
        print("%c\t\t%d\t\t%s\n", r.sym, r.weight, r.code);
    }
}
