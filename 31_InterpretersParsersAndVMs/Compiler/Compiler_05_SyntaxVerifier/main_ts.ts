// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given (the tests moved from the program to rsc/input.txt).
// Changed: the caret column used pos.length (the rest of the line); it is now startpos.length - pos.length, as in main_c.c.
// Changed (D92): Node's standard library replaces Deno's.
import { readFileSync } from 'node:fs';
import process from 'node:process';
import * as readline from 'readline';

const AT = (char: string): boolean => {
    if (pos[0] === char) {
        pos = pos.slice(1);
        return true;
    }
    return false;
};

const TEST = (str: string): boolean => {
    return pos.startsWith(str) &&
        !isAlphaNumeric(pos[str.length]) &&
        pos[str.length] !== '_';
};

const IS = (str: string): boolean => {
    if (TEST(str)) {
        pos = pos.slice(str.length);
        return true;
    }
    return false;
};

let pos: string;
let startpos: string;

const error = (message: string): never => {
    console.log(`false  ${startpos}`);
    console.log(`${' '.repeat(startpos.length - pos.length + 7)}^ ${message}`);
    throw new Error(message);
};

const isAlphaNumeric = (char: string): boolean => {
    return /^[a-zA-Z0-9]$/.test(char);
};

const expr = (level: number): boolean => {
    pos = pos.trimLeft();
    if (AT('(')) {
        if (expr(0) && !AT(')')) error("missing close paren");
    } else if (level <= 4 && IS("not") && expr(6)) {
        // Do nothing
    } else if (TEST("or") || TEST("and") || TEST("not")) {
        error("expected a primary, found an operator");
    } else if (/^\d/.test(pos)) {
        pos = pos.slice(pos.match(/^\d+/)[0].length);
    } else if (/^[a-zA-Z]/.test(pos)) {
        pos = pos.slice(pos.match(/^[a-zA-Z0-9_]+/)[0].length);
    } else {
        error("expected a primary");
    }

    do {
        pos = pos.trimLeft();
    } while (
        level <= 2 && IS("or") ? expr(3) :
        level <= 3 && IS("and") ? expr(4) :
        level <= 4 && (AT('=') || AT('<')) ? expr(5) :
        level === 5 && (pos[0] === '=' || pos[0] === '<') ? error("non-associative") :
        level <= 6 && (AT('+') || AT('-')) ? expr(7) :
        level <= 7 && (AT('*') || AT('/')) ? expr(8) :
        false
    );

    return true;
};

const parse = (source: string): void => {
    startpos = pos = source;
    try {
        expr(0);
        if (pos.length > 0) error("unexpected character following valid parse");
        console.log(` true  ${source}`);
    } catch (e) {
        // Error already logged in the error function
    }
};

const main = (): void => {
    const path: string = process.argv.slice(2).length > 0 ? process.argv.slice(2)[0] : "rsc/input.txt";
    const text: string = readFileSync(path, 'utf8');
    for (const line of text.split(/\r?\n/)) {
        if (line.length > 0) parse(line);
    }
};

main();
