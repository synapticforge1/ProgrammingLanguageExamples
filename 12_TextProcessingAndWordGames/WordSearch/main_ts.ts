// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { readFile } from "node:fs/promises";

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
let state = 12345;

// Next pseudo-random integer in 0..n-1.
function rnd(n: number): number {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
    return (state >>> 8) % n;
}

function shuffle<T>(a: T[]): void {
    for (let i = a.length - 1; i > 0; i--) {
        const j = rnd(i + 1);
        const t = a[i]; a[i] = a[j]; a[j] = t;
    }
}

const DIRS = [[1, 0], [0, 1], [1, 1], [1, -1], [-1, 0], [0, -1], [-1, -1], [-1, 1]];
const N_ROWS = 10;
const N_COLS = 10;
const GRID_SIZE = N_ROWS * N_COLS;
const MIN_WORDS = 25;

class Grid {
    numAttempts = 0;
    cells: string[][] = Array.from({ length: N_ROWS }, () => Array(N_COLS).fill(' '));
    solutions: string[] = [];
}

async function readWords(filename: string): Promise<string[]> {
    const maxLen = Math.max(N_ROWS, N_COLS);
    try {
        const text = await readFile(filename, "utf8");
        
        const words = text.split(/\r?\n/)
            .map((line: string) => {
                return line.trim().toLowerCase();
            })
            .filter((s: string) => s.length >= 3 && s.length <= maxLen && /^[a-z]+$/.test(s));

        return words;
    } catch (error: unknown) {
        // Type guard to satisfy the linter
        if (error instanceof Error) {
            console.error(`Error reading file: ${error.message}`);
        } else {
            console.error(`An unknown error occurred while reading ${filename}`);
        }
        return [];
    }
}

function placeMessage(grid: Grid, msg: string): number {
    const cleanMsg = msg.toUpperCase().replace(/[^A-Z]/g, "");
    if (cleanMsg.length === 0 || cleanMsg.length >= GRID_SIZE) return 0;

    const gapSize = Math.floor(GRID_SIZE / cleanMsg.length);
    for (let i = 0; i < cleanMsg.length; i++) {
        const pos = i * gapSize + rnd(gapSize + 1);
        grid.cells[Math.floor(pos / N_COLS)][pos % N_COLS] = cleanMsg[i];
    }
    return cleanMsg.length;
}

function tryLocation(grid: Grid, word: string, direction: number, pos: number): number {
    const r = Math.floor(pos / N_COLS);
    const c = pos % N_COLS;
    const length = word.length;
    const [dc, dr] = DIRS[direction];

    if ((dc === 1 && (length + c) > N_COLS) ||
        (dc === -1 && (length - 1) > c) ||
        (dr === 1 && (length + r) > N_ROWS) ||
        (dr === -1 && (length - 1) > r)) {
        return 0;
    }

    let rr = r, cc = c, overlaps = 0;
    for (let i = 0; i < length; i++) {
        const cell = grid.cells[rr][cc];
        if (cell !== ' ' && cell !== word[i]) return 0;
        cc += dc; rr += dr;
    }

    rr = r; cc = c;
    for (let i = 0; i < length; i++) {
        if (grid.cells[rr][cc] === word[i]) {
            overlaps++;
        } else {
            grid.cells[rr][cc] = word[i];
        }
        if (i < length - 1) { cc += dc; rr += dr; }
    }

    const placed = length - overlaps;
    if (placed > 0) {
        grid.solutions.push(`${word.padEnd(10)} (${c},${r})(${cc},${rr})`);
    }
    return placed;
}

function tryPlaceWord(grid: Grid, word: string): number {
    const randDir = rnd(DIRS.length);
    const randPos = rnd(GRID_SIZE);

    for (let d = 0; d < DIRS.length; d++) {
        const direction = (d + randDir) % DIRS.length;
        for (let p = 0; p < GRID_SIZE; p++) {
            const pos = (p + randPos) % GRID_SIZE;
            const placed = tryLocation(grid, word, direction, pos);
            if (placed > 0) return placed;
        }
    }
    return 0;
}

function printResult(grid: Grid | null) {
    if (!grid || grid.numAttempts === 0) {
        console.log("No grid to display");
        return;
    }

    console.log(`Attempts: ${grid.numAttempts}`);
    console.log(`Number of words: ${grid.solutions.length}`);
    console.log("\n     0  1  2  3  4  5  6  7  8  9\n");

    grid.cells.forEach((row: string[], i: number) => {
        const formattedRow = row.map(c => ` ${c} `).join("");
        console.log(`${i}   ${formattedRow}`);
    });

    console.log("");
    for (let i = 0; i < grid.solutions.length; i += 2) {
        const line1 = grid.solutions[i];
        const line2 = grid.solutions[i + 1] ? `   ${grid.solutions[i + 1]}` : "";
        console.log(`${line1}${line2}`);
    }
}

async function main() {
    const words = await readWords("rsc/unixdict.txt");
    if (words.length === 0) return;

    let finalGrid: Grid | null = null;

    for (let attempt = 1; attempt <= 100; attempt++) {
        
        shuffle(words);
        const grid = new Grid();
        const msgLen = placeMessage(grid, "Rosetta Code");
        const target = GRID_SIZE - msgLen;

        let filled = 0;
        for (const word of words) {
            filled += tryPlaceWord(grid, word);
            if (filled === target) {
                if (grid.solutions.length >= MIN_WORDS) {
                    grid.numAttempts = attempt; // Use the correct camelCase property
                    finalGrid = grid;
                    break;
                } else break; 
            }
        }
        if (finalGrid) break;
    }
    printResult(finalGrid);
}

main();
