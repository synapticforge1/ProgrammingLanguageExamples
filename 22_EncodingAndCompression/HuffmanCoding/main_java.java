// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
import java.util.*;

public class Main {
    // input is an array of frequencies, indexed by character code
    public static HuffmanTree buildTree(int[] charFreqs) {
        PriorityQueue<HuffmanTree> trees = new PriorityQueue<HuffmanTree>();
        // initially, we have a forest of leaves
        // one for each non-empty character
        for (int i = 0; i < charFreqs.length; i++)
            if (charFreqs[i] > 0)
                trees.offer(new HuffmanLeaf(charFreqs[i], (char)i));

        assert trees.size() > 0;
        // loop until there is only one tree left
        while (trees.size() > 1) {
            // two trees with least frequency
            HuffmanTree a = trees.poll();
            HuffmanTree b = trees.poll();

            // put into new node and re-insert into queue
            trees.offer(new HuffmanNode(a, b));
        }
        return trees.poll();
    }

    public static void collectCodes(HuffmanTree tree, StringBuffer prefix, List<String[]> table) {
        assert tree != null;
        if (tree instanceof HuffmanLeaf) {
            HuffmanLeaf leaf = (HuffmanLeaf)tree;

            // record character, frequency, and code for this leaf (which is just the prefix)
            table.add(new String[] { "" + leaf.value, "" + leaf.frequency, prefix.toString() });

        } else if (tree instanceof HuffmanNode) {
            HuffmanNode node = (HuffmanNode)tree;

            // traverse left
            prefix.append('0');
            collectCodes(node.left, prefix, table);
            prefix.deleteCharAt(prefix.length()-1);

            // traverse right
            prefix.append('1');
            collectCodes(node.right, prefix, table);
            prefix.deleteCharAt(prefix.length()-1);
        }
    }

    public static void main(String[] args) {
        String test = "this is an example for huffman encoding";

        // we will assume that all our characters will have
        // code less than 256, for simplicity
        int[] charFreqs = new int[256];
        // read each character and record the frequencies
        for (char c : test.toCharArray())
            charFreqs[c]++;

        // build tree
        HuffmanTree tree = buildTree(charFreqs);

        // collect the codes, shortest first, then by symbol
        List<String[]> table = new ArrayList<String[]>();
        collectCodes(tree, new StringBuffer(), table);
        table.sort((x, y) -> x[2].length() != y[2].length()
            ? Integer.compare(x[2].length(), y[2].length()) : x[0].compareTo(y[0]));

        // print out results
        System.out.println("Symbol\tWeight\tHuffman Code");
        for (String[] row : table)
            System.out.println(row[0] + "\t\t" + row[1] + "\t\t" + row[2]);
    }
}

abstract class HuffmanTree implements Comparable<HuffmanTree> {
    public final int frequency; // the frequency of this tree
    public final char key; // first symbol of this tree: the tie-break
    public HuffmanTree(int freq, char key) { frequency = freq; this.key = key; }

    // compares on the frequency, then on the first symbol
    public int compareTo(HuffmanTree tree) {
        if (frequency != tree.frequency) return Integer.compare(frequency, tree.frequency);
        return Character.compare(key, tree.key);
    }
}

class HuffmanLeaf extends HuffmanTree {
    public final char value; // the character this leaf represents

    public HuffmanLeaf(int freq, char val) {
        super(freq, val);
        value = val;
    }
}

class HuffmanNode extends HuffmanTree {
    public final HuffmanTree left, right; // subtrees

    public HuffmanNode(HuffmanTree l, HuffmanTree r) {
        super(l.frequency + r.frequency, l.key);
        left = l;
        right = r;
    }
}
