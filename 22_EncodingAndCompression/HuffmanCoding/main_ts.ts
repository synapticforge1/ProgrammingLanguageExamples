// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
    symbol: string;
    weight: number;
    code: string;
    left: Node | null;
    right: Node | null;

    constructor(symbol: string, weight: number);
    constructor(weight: number, left: Node, right: Node);
    constructor(symbolOrWeight: string | number, weightOrLeft?: number | Node, right?: Node) {
        if (typeof symbolOrWeight === 'string') {
            this.symbol = symbolOrWeight;
            this.weight = weightOrLeft as number;
            this.left = null;
            this.right = null;
        } else {
            this.weight = symbolOrWeight;
            this.left = weightOrLeft as Node;
            this.right = right as Node;
            this.symbol = (weightOrLeft as Node).symbol;
        }
        this.code = '';
    }
}

function encode(symb2freq: Map<string, number>): Node[] {
    const heap = new PriorityQueue<Node>((a, b) => a.weight - b.weight || (a.symbol < b.symbol ? -1 : a.symbol > b.symbol ? 1 : 0));
    for (const [symbol, freq] of symb2freq.entries()) {
        heap.enqueue(new Node(symbol, freq));
    }

    while (heap.size() > 1) {
        const left = heap.dequeue()!;
        const right = heap.dequeue()!;
        const parent = new Node(left.weight + right.weight, left, right);
        heap.enqueue(parent);
    }

    const root = heap.dequeue()!;
    const result: Node[] = [];
    generateCodes(root, "", result);
    result.sort((a, b) => {
        if (a.code.length !== b.code.length) {
            return a.code.length - b.code.length;
        }
        return a.symbol.charCodeAt(0) - b.symbol.charCodeAt(0);
    });
    return result;
}

function generateCodes(node: Node, code: string, result: Node[]): void {
    if (node.left === null && node.right === null) {
        node.code = code;
        result.push(node);
        return;
    }
    if (node.left) generateCodes(node.left, code + "0", result);
    if (node.right) generateCodes(node.right, code + "1", result);
}

function main() {
    const txt = "this is an example for huffman encoding";
    const symb2freq = new Map<string, number>();
    for (const ch of txt) {
        symb2freq.set(ch, (symb2freq.get(ch) || 0) + 1);
    }

    const huff = encode(symb2freq);
    console.log("Symbol\tWeight\tHuffman Code");
    for (const node of huff) {
        console.log(`${node.symbol}\t\t${symb2freq.get(node.symbol)}\t\t${node.code}`);
    }
}

class PriorityQueue<T> {
    private heap: T[] = [];
    private compare: (a: T, b: T) => number;

    constructor(compareFunction: (a: T, b: T) => number) {
        this.compare = compareFunction;
    }

    enqueue(item: T): void {
        this.heap.push(item);
        this.bubbleUp();
    }

    dequeue(): T | undefined {
        const max = this.heap[0];
        const end = this.heap.pop();
        if (this.heap.length > 0 && end !== undefined) {
            this.heap[0] = end;
            this.bubbleDown();
        }
        return max;
    }

    size(): number {
        return this.heap.length;
    }

    private bubbleUp(): void {
        let index = this.heap.length - 1;
        const element = this.heap[index];
        while (index > 0) {
            const parentIndex = Math.floor((index - 1) / 2);
            const parent = this.heap[parentIndex];
            if (this.compare(element, parent) >= 0) break;
            this.heap[parentIndex] = element;
            this.heap[index] = parent;
            index = parentIndex;
        }
    }

    private bubbleDown(): void {
        let index = 0;
        const length = this.heap.length;
        const element = this.heap[0];
        while (true) {
            const leftChildIndex = 2 * index + 1;
            const rightChildIndex = 2 * index + 2;
            let leftChild, rightChild;
            let swap = null;

            if (leftChildIndex < length) {
                leftChild = this.heap[leftChildIndex];
                if (this.compare(leftChild, element) < 0) {
                    swap = leftChildIndex;
                }
            }

            if (rightChildIndex < length) {
                rightChild = this.heap[rightChildIndex];
                if (
                    (swap === null && this.compare(rightChild, element) < 0) ||
                    (swap !== null && this.compare(rightChild, leftChild!) < 0)
                ) {
                    swap = rightChildIndex;
                }
            }

            if (swap === null) break;
            this.heap[index] = this.heap[swap];
            this.heap[swap] = element;
            index = swap;
        }
    }
}

main();

