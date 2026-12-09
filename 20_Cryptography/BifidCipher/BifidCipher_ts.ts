#! deno run
import * as math from 'npm:mathjs';
import * as string from 'npm:string';

type Tuple<T> = [T, ...T[]];
type Square = Tuple<Tuple<string>[]>;
type PolybiusMap = { [key: string]: [number, number] };

function group<T>(it: Iterable<T>, n: number): IterableIterator<Tuple<T>> {
    const iterator = it[Symbol.iterator]();
    return {
        [Symbol.iterator]() {
            return this;
        },
        next(): IteratorResult<Tuple<T>> {
            let item;
            const chunk: T[] = [];
            for (let i = 0; i < n; i++) {
                item = iterator.next();
                if (item.done) {
                    if (chunk.length === 0) return { done: true, value: null };
                    while (chunk.length < n) {
                        chunk.push(null);
                    }
                    return { done: false, value: chunk as Tuple<T> };
                }
                chunk.push(item.value);
            }
            return { done: false, value: chunk as Tuple<T> };
        },
    };
}

function polybiusSquare(alphabet: string): Square {
    const size = math.ceil(math.sqrt(alphabet.length));
    const groups = group(alphabet, size);
    const square: Square = [];
    for (let group of groups) {
        square.push(group);
    }
    return square;
}

function polybiusMap(square: Square): PolybiusMap {
    const map: PolybiusMap = {};
    square.forEach((row, i) => {
        row.forEach((char, j) => {
            if (char !== null) {
                map[char] = [i + 1, j + 1];
            }
        });
    });
    return map;
}

function encrypt(message: string, square: Square): string {
    const map = polybiusMap(square);
    const pairs = [];
    for (const c of message) {
        if (c in map) {
            pairs.push(...map[c]);
        }
    }
    const groupedPairs = group(pairs, 2);
    let encrypted = '';
    for (const [x, y] of groupedPairs) {
        encrypted += square[x - 1][y - 1];
    }
    return encrypted;
}

function decrypt(message: string, square: Square): string {
    const map = polybiusMap(square);
    const pairs = [];
    for (const c of message) {
        if (c in map) {
            pairs.push(map[c][0], map[c][1]);
        }
    }
    const groupedPairs = group(pairs, message.length);
    let decrypted = '';
    for (const [x, y] of groupedPairs) {
        decrypted += square[x - 1][y - 1];
    }
    return decrypted;
}

function normalize(message: string): string {
    return message.toUpperCase().replace(/J/g, "I");
}

const TYPICAL_POLYBIUS_SQUARE = polybiusSquare(
    "ABCDEFGHIKLMNOPQRSTUVWXYZ"
);

const EXAMPLE_POLYBIUS_SQUARE = polybiusSquare(
    "BGWKZQPNDSIOAXEFCLUMTHYVR"
);

function main(): void {
    const testCases: [string, Square][] = [
        ["ATTACKATDAWN", TYPICAL_POLYBIUS_SQUARE],
        ["FLEEATONCE", EXAMPLE_POLYBIUS_SQUARE],
        ["FLEEATONCE", TYPICAL_POLYBIUS_SQUARE],
        [
            normalize("The invasion will start on the first of January"),
            polybiusSquare("PLAYFIREXMBCDGHKNOQSTUVWZ"),
        ],
        [
            "THE INVASION WILL START ON THE FIRST OF JANUARY",
            polybiusSquare("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"),
        ],
    ];

    for (const [message, square] of testCases) {
        console.log(square);
        console.log("Message  :", message);
        console.log("Encrypted:", encrypt(message, square));
        console.log("Decrypted:", decrypt(encrypt(message, square), square));
        console.log("");
    }
}

main();


