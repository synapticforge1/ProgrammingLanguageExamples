// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given; the whole file is read at once (the readline loop lost the line and column count across lines and comments); the output columns match the task output (name padded to 14, one space, then the value; a string keeps its \n escape).
// Changed (D92): a constant object replaces the enum, because Node only strips types.
import * as fs from 'node:fs';

// following two must remain in the same order
const TokenType = {
    EOI: 0, Mul: 1, Div: 2, Mod: 3, Add: 4, Sub: 5, Negate: 6, Not: 7, Lss: 8, Leq: 9, Gtr: 10,
    Geq: 11, Eq: 12, Neq: 13, Assign: 14, And: 15, Or: 16, If: 17, Else: 18, While: 19, Print: 20,
    Putc: 21, Lparen: 22, Rparen: 23, Lbrace: 24, Rbrace: 25, Semi: 26, Comma: 27, Ident: 28,
    Integer: 29, String: 30,
} as const;
type TokenType = (typeof TokenType)[keyof typeof TokenType];

const allSyms = ["End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
    "Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal",
    "Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or", "Keyword_if",
    "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
    "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier",
    "Integer", "String"];

// single character only symbols
const symbols: { [key: string]: TokenType } = {
    '{': TokenType.Lbrace, '}': TokenType.Rbrace, '(': TokenType.Lparen, ')': TokenType.Rparen,
    '+': TokenType.Add, '-': TokenType.Sub, '*': TokenType.Mul, '%': TokenType.Mod,
    ';': TokenType.Semi, ',': TokenType.Comma
};

const keyWords: { [key: string]: TokenType } = {
    'if': TokenType.If, 'else': TokenType.Else, 'print': TokenType.Print,
    'putc': TokenType.Putc, 'while': TokenType.While
};

let theCh = " ";    // dummy first char - but it must be a space
let theCol = 0;
let theLine = 1;
let src = "";
let pos = 0;

// show error and exit
function error(line: number, col: number, msg: string): never {
    console.log(line, col, msg);
    process.exit(1);
}

// get the next character from the input
function nextCh(): string {
    theCh = pos < src.length ? src[pos++] : '';
    theCol++;
    if (theCh === '\n') {
        theLine++;
        theCol = 0;
    }
    return theCh;
}

// 'x' - character constants
function charLit(errLine: number, errCol: number): [TokenType, number, number, number] {
    let n = nextCh().charCodeAt(0);              // skip opening quote
    if (theCh === '\'') {
        error(errLine, errCol, "empty character constant");
    } else if (theCh === '\\') {
        nextCh();
        if (theCh === 'n') {
            n = 10;
        } else if (theCh === '\\') {
            n = '\\'.charCodeAt(0);
        } else {
            error(errLine, errCol, `unknown escape sequence \\${theCh}`);
        }
    }
    if (nextCh() !== '\'') {
        error(errLine, errCol, "multi-character constant");
    }
    nextCh();
    return [TokenType.Integer, errLine, errCol, n];
}

// process divide or comments
function divOrCmt(errLine: number, errCol: number): [TokenType, number, number] | [TokenType, number, number, number | string] {
    if (nextCh() !== '*') {
        return [TokenType.Div, errLine, errCol];
    }

    // comment found
    nextCh();
    while (true) {
        if (theCh === '*') {
            if (nextCh() === '/') {
                nextCh();
                return gettok();
            }
        } else if (theCh === '') {
            error(errLine, errCol, "EOF in comment");
        } else {
            nextCh();
        }
    }
}

// "string"
function stringLit(start: string, errLine: number, errCol: number): [TokenType, number, number, string] {
    let text = "";

    while (nextCh() !== start) {
        if (theCh === '') {
            error(errLine, errCol, "EOF while scanning string literal");
        }
        if (theCh === '\n') {
            error(errLine, errCol, "EOL while scanning string literal");
        }
        if (theCh === '\\') {
            nextCh();
            if (theCh !== 'n') {
                error(errLine, errCol, `escape sequence unknown \\${theCh}`);
            }
            theCh = '\n';
        }
        text += theCh;
    }

    nextCh();
    return [TokenType.String, errLine, errCol, text];
}

// handle identifiers and integers
function identOrInt(errLine: number, errCol: number): [TokenType, number, number, number | string] {
    let isNumber = true;
    let text = "";

    while (/[a-zA-Z0-9_]/.test(theCh)) {
        text += theCh;
        if (!/\d/.test(theCh)) {
            isNumber = false;
        }
        nextCh();
    }

    if (text.length === 0) {
        error(errLine, errCol, `ident_or_int: unrecognized character: (${theCh.charCodeAt(0)}) '${theCh}'`);
    }

    if (/^\d/.test(text)) {
        if (!isNumber) {
            error(errLine, errCol, `invalid number: ${text}`);
        }
        const n = parseInt(text);
        return [TokenType.Integer, errLine, errCol, n];
    }

    if (text in keyWords) {
        return [keyWords[text], errLine, errCol, 0];
    }

    return [TokenType.Ident, errLine, errCol, text];
}

// look ahead for '>=', etc.
function follow(expect: string, ifyes: TokenType, ifno: TokenType, errLine: number, errCol: number): [TokenType, number, number] {
    if (nextCh() === expect) {
        nextCh();
        return [ifyes, errLine, errCol];
    }

    if (ifno === TokenType.EOI) {
        error(errLine, errCol, `follow: unrecognized character: (${theCh.charCodeAt(0)}) '${theCh}'`);
    }

    return [ifno, errLine, errCol];
}

// return the next token type
function gettok(): [TokenType, number, number] | [TokenType, number, number, number | string] {
    while (/\s/.test(theCh)) {
        nextCh();
    }

    const errLine = theLine;
    const errCol = theCol;

    if (theCh === '') return [TokenType.EOI, errLine, errCol];
    else if (theCh === '/') return divOrCmt(errLine, errCol);
    else if (theCh === '\'') return charLit(errLine, errCol);
    else if (theCh === '<') return follow('=', TokenType.Leq, TokenType.Lss, errLine, errCol);
    else if (theCh === '>') return follow('=', TokenType.Geq, TokenType.Gtr, errLine, errCol);
    else if (theCh === '=') return follow('=', TokenType.Eq, TokenType.Assign, errLine, errCol);
    else if (theCh === '!') return follow('=', TokenType.Neq, TokenType.Not, errLine, errCol);
    else if (theCh === '&') return follow('&', TokenType.And, TokenType.EOI, errLine, errCol);
    else if (theCh === '|') return follow('|', TokenType.Or, TokenType.EOI, errLine, errCol);
    else if (theCh === '"') return stringLit(theCh, errLine, errCol);
    else if (theCh in symbols) {
        const sym = symbols[theCh];
        nextCh();
        return [sym, errLine, errCol];
    }
    else return identOrInt(errLine, errCol);
}

// main driver
function main() {
    const name = process.argv.length > 2 ? process.argv[2] : "rsc/input.txt";
    try {
        src = fs.readFileSync(name, "utf8");
    } catch (e) {
        error(0, 0, `Can't open ${name}`);
    }

    while (true) {
        const t = gettok();
        const tok = t[0];
        const line = t[1];
        const col = t[2];

        let out = `${line.toString().padStart(5)}  ${col.toString().padStart(5)} ${allSyms[tok].padEnd(14)}`;

        if (tok === TokenType.Integer) out += ` ${t[3]}`;
        else if (tok === TokenType.Ident) out += ` ${t[3]}`;
        else if (tok === TokenType.String) out += ` "${(t[3] as string).replace(/\n/g, "\\n")}"`;
        console.log(out);

        if (tok === TokenType.EOI) {
            break;
        }
    }
}

main();
