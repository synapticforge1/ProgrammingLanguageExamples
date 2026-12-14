// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated for Bun (constants and state initialised before use). See ATTRIBUTION.md.
const fs = require('fs');

const UNDEFINED = -1;
const LEAF_NODE = Number.MAX_SAFE_INTEGER;

class SuffixTree {
    constructor(aWord) {
        this.text = Array.from(aWord);
        this.text.push('\uF123'); // Terminal character

        this.nodes = new Array(2 * this.text.length);
        this.textIndex = 0;
        this.currentNode = 0;
        this.needParentLink = UNDEFINED;
        this.remainder = 0;
        this.leafIndexGenerator = 0;
        this.activeLength = 0;
        this.activeEdge = 0;

        this.root = this.newNode(UNDEFINED, UNDEFINED);
        this.activeNode = this.root;

        for (let i = 0; i < this.text.length; i++) {
            this.extendSuffixTree(this.text[i]);
        }
    }

    getLongestRepeatedSubstrings() {
        const indexes = this.doTraversal();
        const word = this.text.slice(0, this.text.length - 1).join('');
        const result = {};

        if (indexes[0] > 0) {
            for (let i = 1; i < indexes.length; i++) {
                const substring = word.substring(indexes[i], indexes[i] + indexes[0]);
                if (!result[substring]) {
                    result[substring] = new Set();
                }
                result[substring].add(indexes[i]);
            }
        }

        return result;
    }

    extendSuffixTree(aCharacter) {
        this.needParentLink = UNDEFINED;
        this.remainder++;

        while (this.remainder > 0) {
            if (this.activeLength === 0) {
                this.activeEdge = this.textIndex;
            }

            if (!this.nodes[this.activeNode].children.hasOwnProperty(this.text[this.activeEdge])) {
                const leaf = this.newNode(this.textIndex, LEAF_NODE);
                this.nodes[this.activeNode].children[this.text[this.activeEdge]] = leaf;
                this.addSuffixLink(this.activeNode);
            } else {
                const next = this.nodes[this.activeNode].children[this.text[this.activeEdge]];
                if (this.walkDown(next)) {
                    continue;
                }

                if (this.text[this.nodes[next].start + this.activeLength] === aCharacter) {
                    this.activeLength++;
                    this.addSuffixLink(this.activeNode);
                    break;
                }

                const split = this.newNode(this.nodes[next].start, this.nodes[next].start + this.activeLength);
                this.nodes[this.activeNode].children[this.text[this.activeEdge]] = split;
                const leaf = this.newNode(this.textIndex, LEAF_NODE);
                this.nodes[split].children[aCharacter] = leaf;
                this.nodes[next].start += this.activeLength;
                this.nodes[split].children[this.text[this.nodes[next].start]] = next;
                this.addSuffixLink(split);
            }

            this.remainder--;

            if (this.activeNode === this.root && this.activeLength > 0) {
                this.activeLength--;
                this.activeEdge = this.textIndex - this.remainder + 1;
            } else {
                this.activeNode = (this.nodes[this.activeNode].parentLink > 0) ? this.nodes[this.activeNode].parentLink : this.root;
            }
        }

        this.textIndex++;
    }

    walkDown(aNode) {
        if (this.activeLength >= this.nodes[aNode].edgeLength(this.textIndex)) {
            this.activeEdge += this.nodes[aNode].edgeLength(this.textIndex);
            this.activeLength -= this.nodes[aNode].edgeLength(this.textIndex);
            this.activeNode = aNode;

            return true;
        }

        return false;
    }

    addSuffixLink(aNode) {
        if (this.needParentLink !== UNDEFINED) {
            this.nodes[this.needParentLink].parentLink = aNode;
        }

        this.needParentLink = aNode;
    }

    newNode(aStart, aEnd) {
        const node = new Node(aStart, aEnd);
        node.leafIndex = (aEnd === LEAF_NODE) ? this.leafIndexGenerator++ : UNDEFINED;
        this.nodes[this.currentNode] = node;

        return this.currentNode++;
    }

    doTraversal() {
        const indexes = [UNDEFINED];

        return this.traversal(indexes, this.nodes[this.root], 0);
    }

    traversal(aIndexes, aNode, aHeight) {
        if (aNode.leafIndex === UNDEFINED) {
            for (const index of Object.values(aNode.children)) {
                const child = this.nodes[index];
                this.traversal(aIndexes, child, aHeight + child.edgeLength(this.textIndex));
            }
        } else if (aIndexes[0] < aHeight - aNode.edgeLength(this.textIndex)) {
            aIndexes.length = 0;
            aIndexes.push(aHeight - aNode.edgeLength(this.textIndex));
            aIndexes.push(aNode.leafIndex);
        } else if (aIndexes[0] === aHeight - aNode.edgeLength(this.textIndex)) {
            aIndexes.push(aNode.leafIndex);
        }

        return aIndexes;
    }



}

class Node {
    constructor(aStart, aEnd) {
        this.start = aStart;
        this.end = aEnd;
        this.parentLink = 0;
        this.leafIndex = 0;
        this.children = {};
    }

    edgeLength(textIndex) {
        return Math.min(this.end, textIndex + 1) - this.start;
    }
}


// Prints the first (smallest) of the longest repeated substrings.
function report(label, tree) {
    const substrings = Object.keys(tree.getLongestRepeatedSubstrings()).sort();
    console.log(`  ${label} is: ${substrings.length === 0 ? "No repeated substring" : substrings[0]}`);
}

function main() {
    const tests = ["GEEKSFORGEEKS", "AAAAAAAAAA", "ABCDEFG", "ABABABA", "ATCGATCGA", "banana", "abcpqrabpqpq", "pqrpqpqabab"];
    console.log("Longest Repeated Substring in:\n");
    for (const test of tests) {
        report(test + "$", new SuffixTree(test));
    }
    console.log();

    const limits = [1000, 10000, 100000];
    const contents = fs.readFileSync('piDigits.txt', 'utf8');

    for (const limit of limits) {
        const piDigits = contents.substring(0, limit);

        const start = Date.now();
        const suffixTree = new SuffixTree(piDigits);
        report(`first ${limit} d.p. of Pi`, suffixTree);
        const end = Date.now();

        console.error(`  (this took ${end - start}ms)`);
    }

    console.log("\nTimings are written to stderr.");
}

main();
