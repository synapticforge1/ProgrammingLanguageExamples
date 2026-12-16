// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. Reads input.txt when no file is given. See ATTRIBUTION.md.
const fs = require("fs");

const TOKEN_NAMES = ["End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract", "Op_negate",
    "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal", "Op_assign",
    "Op_and", "Op_or", "Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
    "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String"];
const [tkEOI, tkMul, tkDiv, tkMod, tkAdd, tkSub, tkNegate, tkNot, tkLss, tkLeq, tkGtr, tkGeq, tkEql, tkNeq, tkAssign,
    tkAnd, tkOr, tkIf, tkElse, tkWhile, tkPrint, tkPutc, tkLparen, tkRparen, tkLbrace, tkRbrace, tkSemi, tkComma,
    tkIdent, tkInteger, tkString] = TOKEN_NAMES.map((_, i) => i);

const NODE_NAMES = ["Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign",
    "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual",
    "Equal", "NotEqual", "And", "Or"];
const [ndIdent, ndString, ndInteger, ndSequence, ndIf, ndPrtc, ndPrts, ndPrti, ndWhile, ndAssign, ndNegate, ndNot] =
    NODE_NAMES.map((_, i) => i);

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
const PRECEDENCE = [-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1];
// node type made for each binary operator token
const BINARY_NODE = [-1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24];
const isBinary = (t) => PRECEDENCE[t] >= 4 && PRECEDENCE[t] <= 13;

let tokens = [];
let pos = 0;
let token;

function reportError(line, col, msg) {
    console.error(`(${line}, ${col}) error : ${msg}`);
    process.exit(1);
}

function loadTokens(text) {
    for (const raw of text.split("\n")) {
        const line = raw.trimEnd();
        if (line.trim() === "") continue;
        // [ ]*{lineno}[ ]+{colno}[ ]+token[ ]+optional
        const m = /^\s*(\d+)\s+(\d+)\s+(\S+)\s*(.*)$/.exec(line);
        if (!m) reportError(0, 0, `Bad line ${line}`);
        const tok = TOKEN_NAMES.indexOf(m[3]);
        if (tok < 0) reportError(0, 0, `Unknown token ${m[3]}`);
        tokens.push({ tok, errLn: +m[1], errCol: +m[2], text: m[4] });
    }
}

function getTok() {
    token = pos < tokens.length ? tokens[pos++] : { tok: tkEOI, errLn: 0, errCol: 0, text: "" };
}

const makeNode = (nodeType, left, right = null) => ({ nodeType, left, right, value: "" });
const makeLeaf = (nodeType, value) => ({ nodeType, left: null, right: null, value });

function expect(msg, s) {
    if (token.tok === s) {
        getTok();
        return;
    }
    reportError(token.errLn, token.errCol, `${msg}: Expecting '${TOKEN_NAMES[s]}', found '${TOKEN_NAMES[token.tok]}'`);
}

function expr(p) {
    let x = null;
    switch (token.tok) {
        case tkLparen:
            x = parenExpr();
            break;
        case tkSub:
        case tkAdd: {
            const op = token.tok;
            getTok();
            const node = expr(PRECEDENCE[tkNegate]);
            x = op === tkSub ? makeNode(ndNegate, node) : node;
            break;
        }
        case tkNot:
            getTok();
            x = makeNode(ndNot, expr(PRECEDENCE[tkNot]));
            break;
        case tkIdent:
            x = makeLeaf(ndIdent, token.text);
            getTok();
            break;
        case tkInteger:
            x = makeLeaf(ndInteger, token.text);
            getTok();
            break;
        default:
            reportError(token.errLn, token.errCol, `Expecting a primary, found: ${TOKEN_NAMES[token.tok]}`);
    }
    while (isBinary(token.tok) && PRECEDENCE[token.tok] >= p) {
        const op = token.tok;
        getTok();
        const node = expr(PRECEDENCE[op] + 1);
        x = makeNode(BINARY_NODE[op], x, node);
    }
    return x;
}

function parenExpr() {
    expect("parenExpr", tkLparen);
    const t = expr(0);
    expect("parenExpr", tkRparen);
    return t;
}

function stmt() {
    let t = null;
    switch (token.tok) {
        case tkIf: {
            getTok();
            const e = parenExpr();
            const s = stmt();
            let s2 = null;
            if (token.tok === tkElse) {
                getTok();
                s2 = stmt();
            }
            t = makeNode(ndIf, e, makeNode(ndIf, s, s2));
            break;
        }
        case tkPutc: {
            getTok();
            const e = parenExpr();
            t = makeNode(ndPrtc, e);
            expect("Putc", tkSemi);
            break;
        }
        case tkPrint: {
            getTok();
            expect("Print", tkLparen);
            for (;;) {
                let e;
                if (token.tok === tkString) {
                    e = makeNode(ndPrts, makeLeaf(ndString, token.text));
                    getTok();
                } else {
                    e = makeNode(ndPrti, expr(0));
                }
                t = makeNode(ndSequence, t, e);
                if (token.tok !== tkComma) break;
                getTok();
            }
            expect("Print", tkRparen);
            expect("Print", tkSemi);
            break;
        }
        case tkSemi:
            getTok();
            break;
        case tkIdent: {
            const v = makeLeaf(ndIdent, token.text);
            getTok();
            expect("assign", tkAssign);
            const e = expr(0);
            t = makeNode(ndAssign, v, e);
            expect("assign", tkSemi);
            break;
        }
        case tkWhile: {
            getTok();
            const e = parenExpr();
            const s = stmt();
            t = makeNode(ndWhile, e, s);
            break;
        }
        case tkLbrace:
            getTok();
            while (token.tok !== tkRbrace && token.tok !== tkEOI) {
                t = makeNode(ndSequence, t, stmt());
            }
            expect("Lbrace", tkRbrace);
            break;
        case tkEOI:
            break;
        default:
            reportError(token.errLn, token.errCol, `expecting start of statement, found '${TOKEN_NAMES[token.tok]}'`);
    }
    return t;
}

function parse() {
    let t = null;
    getTok();
    do {
        t = makeNode(ndSequence, t, stmt());
    } while (token.tok !== tkEOI);
    return t;
}

function prtAst(t, out) {
    if (t === null) {
        out.push(";");
    } else if (t.nodeType === ndIdent || t.nodeType === ndInteger || t.nodeType === ndString) {
        out.push(NODE_NAMES[t.nodeType].padEnd(14) + t.value);
    } else {
        out.push(NODE_NAMES[t.nodeType]);
        prtAst(t.left, out);
        prtAst(t.right, out);
    }
}

const inName = process.argv.length > 2 ? process.argv[2] : "input.txt";
loadTokens(fs.readFileSync(inName, "utf8"));
const out = [];
prtAst(parse(), out);
process.stdout.write(out.join("\n") + "\n");
