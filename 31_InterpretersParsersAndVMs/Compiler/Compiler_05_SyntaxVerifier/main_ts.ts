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
    console.log(`${' '.repeat(pos.length + 7)}^ ${message}`);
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

const tests: string[] = [
    "3 + not 5",
    "3 + (not 5)",
    "(42 + 3",
    "(42 + 3 some_other_syntax_error",
    "not 3 < 4 or (true or 3/4+8*5-5*2 < 56) and 4*3 < 12 or not true",
    "and 3 < 2",
    "not 7 < 2",
    "2 < 3 < 4",
    "2 < foobar - 3 < 4",
    "2 < foobar and 3 < 4",
    "4 * (32 - 16) + 9 = 73",
    "235 76 + 1",
    "a + b = not c and false",
    "a + b = (not c) and false",
    "a + b = (not c and false)",
    "ab_c / bd2 or < e_f7",
    "g not = h",
    "i++",
    "j & k",
    "l or _m",
    "wombat",
    "WOMBAT or monotreme",
    "a + b - c * d / e < f and not ( g = h )",
    "$",
];

const main = (): void => {
    for (const test of tests) {
        parse(test);
    }
};

main();

