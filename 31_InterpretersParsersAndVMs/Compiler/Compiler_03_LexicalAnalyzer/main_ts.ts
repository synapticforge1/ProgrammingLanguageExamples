import * as fs from 'fs';
import * as readline from 'readline';

// following two must remain in the same order
enum TokenType {
    EOI, Mul, Div, Mod, Add, Sub, Negate, Not, Lss, Leq, Gtr,
    Geq, Eq, Neq, Assign, And, Or, If, Else, While, Print,
    Putc, Lparen, Rparen, Lbrace, Rbrace, Semi, Comma, Ident,
    Integer, String
}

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
let inputFile: readline.Interface;

// show error and exit
function error(line: number, col: number, msg: string): never {
    console.log(line, col, msg);
    process.exit(1);
}

// get the next character from the input
function nextCh(): string {
    if (inputFile.line) {
        theCh = inputFile.line[theCol];
        theCol++;
        if (theCh === '\n') {
            theLine++;
            theCol = 0;
        }
    } else {
        theCh = '';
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
async function main() {
    if (process.argv.length > 2) {
        try {
            const fileStream = fs.createReadStream(process.argv[2]);
            inputFile = readline.createInterface({
                input: fileStream,
                crlfDelay: Infinity
            });
        } catch (e) {
            error(0, 0, `Can't open ${process.argv[2]}`);
        }
    } else {
        inputFile = readline.createInterface({
            input: process.stdin,
            output: process.stdout
        });
    }

    for await (const line of inputFile) {
        inputFile.line = line + '\n';
        theCol = 0;

        while (theCol < inputFile.line.length) {
            const t = gettok();
            const tok = t[0];
            const line = t[1];
            const col = t[2];

            process.stdout.write(`${line.toString().padStart(5)}  ${col.toString().padStart(5)}   ${allSyms[tok].padEnd(14)}`);

            if (tok === TokenType.Integer) console.log(`   ${t[3].toString().padStart(5)}`);
            else if (tok === TokenType.Ident) console.log(`  ${t[3]}`);
            else if (tok === TokenType.String) console.log(`  "${t[3]}"`);
            else console.log();

            if (tok === TokenType.EOI) {
                process.exit(0);
            }
        }
    }
}

main();

