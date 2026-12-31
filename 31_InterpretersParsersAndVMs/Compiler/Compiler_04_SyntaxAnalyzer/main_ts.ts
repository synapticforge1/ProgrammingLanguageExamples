// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given (a file read replaces the readline stream, which has no read(); tokens keep quoted strings whole; node names are padded to 14 columns like the other versions).
import * as fs from 'fs';

const tk_EOI = 0, tk_Mul = 1, tk_Div = 2, tk_Mod = 3, tk_Add = 4, tk_Sub = 5, tk_Negate = 6, tk_Not = 7, tk_Lss = 8, tk_Leq = 9, tk_Gtr = 10,
    tk_Geq = 11, tk_Eql = 12, tk_Neq = 13, tk_Assign = 14, tk_And = 15, tk_Or = 16, tk_If = 17, tk_Else = 18, tk_While = 19, tk_Print = 20,
    tk_Putc = 21, tk_Lparen = 22, tk_Rparen = 23, tk_Lbrace = 24, tk_Rbrace = 25, tk_Semi = 26, tk_Comma = 27, tk_Ident = 28,
    tk_Integer = 29, tk_String = 30;

const nd_Ident = 0, nd_String = 1, nd_Integer = 2, nd_Sequence = 3, nd_If = 4, nd_Prtc = 5, nd_Prts = 6, nd_Prti = 7, nd_While = 8,
    nd_Assign = 9, nd_Negate = 10, nd_Not = 11, nd_Mul = 12, nd_Div = 13, nd_Mod = 14, nd_Add = 15, nd_Sub = 16, nd_Lss = 17, nd_Leq = 18,
    nd_Gtr = 19, nd_Geq = 20, nd_Eql = 21, nd_Neq = 22, nd_And = 23, nd_Or = 24;

const Tokens: [string, boolean, boolean, boolean, number, number][] = [
    ["EOI", false, false, false, -1, -1],
    ["*", false, true, false, 13, nd_Mul],
    ["/", false, true, false, 13, nd_Div],
    ["%", false, true, false, 13, nd_Mod],
    ["+", false, true, false, 12, nd_Add],
    ["-", false, true, false, 12, nd_Sub],
    ["-", false, false, true, 14, nd_Negate],
    ["!", false, false, true, 14, nd_Not],
    ["<", false, true, false, 10, nd_Lss],
    ["<=", false, true, false, 10, nd_Leq],
    [">", false, true, false, 10, nd_Gtr],
    [">=", false, true, false, 10, nd_Geq],
    ["==", false, true, false, 9, nd_Eql],
    ["!=", false, true, false, 9, nd_Neq],
    ["=", false, false, false, -1, nd_Assign],
    ["&&", false, true, false, 5, nd_And],
    ["||", false, true, false, 4, nd_Or],
    ["if", false, false, false, -1, nd_If],
    ["else", false, false, false, -1, -1],
    ["while", false, false, false, -1, nd_While],
    ["print", false, false, false, -1, -1],
    ["putc", false, false, false, -1, -1],
    ["(", false, false, false, -1, -1],
    [")", false, false, false, -1, -1],
    ["{", false, false, false, -1, -1],
    ["}", false, false, false, -1, -1],
    [";", false, false, false, -1, -1],
    [",", false, false, false, -1, -1],
    ["Ident", false, false, false, -1, nd_Ident],
    ["Integer literal", false, false, false, -1, nd_Integer],
    ["String literal", false, false, false, -1, nd_String]
];

const all_syms: { [key: string]: number } = {
    "End_of_input": tk_EOI, "Op_multiply": tk_Mul,
    "Op_divide": tk_Div, "Op_mod": tk_Mod,
    "Op_add": tk_Add, "Op_subtract": tk_Sub,
    "Op_negate": tk_Negate, "Op_not": tk_Not,
    "Op_less": tk_Lss, "Op_lessequal": tk_Leq,
    "Op_greater": tk_Gtr, "Op_greaterequal": tk_Geq,
    "Op_equal": tk_Eql, "Op_notequal": tk_Neq,
    "Op_assign": tk_Assign, "Op_and": tk_And,
    "Op_or": tk_Or, "Keyword_if": tk_If,
    "Keyword_else": tk_Else, "Keyword_while": tk_While,
    "Keyword_print": tk_Print, "Keyword_putc": tk_Putc,
    "LeftParen": tk_Lparen, "RightParen": tk_Rparen,
    "LeftBrace": tk_Lbrace, "RightBrace": tk_Rbrace,
    "Semicolon": tk_Semi, "Comma": tk_Comma,
    "Identifier": tk_Ident, "Integer": tk_Integer,
    "String": tk_String
};

const Display_nodes = ["Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts",
    "Prti", "While", "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add",
    "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal", "NotEqual",
    "And", "Or"];

const TK_NAME = 0;
const TK_RIGHT_ASSOC = 1;
const TK_IS_BINARY = 2;
const TK_IS_UNARY = 3;
const TK_PRECEDENCE = 4;
const TK_NODE = 5;

let input_lines: string[] = [];
let err_line: number | null = null;
let err_col: number | null = null;
let tok: number | null = null;
let tok_text: string | null = null;
let tok_other: string | null = null;

function error(msg: string): void {
    console.error(`(${err_line}, ${err_col}) ${msg}`);
    process.exit(1);
}

function gettok(): void {
    const line = input_lines.shift();
    if (line === undefined) {
        error("empty line");
    }

    // split on whitespace, keeping a double-quoted string together
    const line_list = line!.match(/"[^"]*"|\S+/g) as string[];
    err_line = parseInt(line_list[0]);
    err_col = parseInt(line_list[1]);
    tok_text = line_list[2];

    tok = all_syms[tok_text];
    if (tok === undefined) {
        error(`Unknown token ${tok_text}`);
    }

    tok_other = null;
    if ([tk_Integer, tk_Ident, tk_String].includes(tok)) {
        tok_other = line_list[3];
    }
}

class Node {
    node_type: number;
    left: Node | null;
    right: Node | null;
    value: any;

    constructor(node_type: number, left: Node | null = null, right: Node | null = null, value: any = null) {
        this.node_type = node_type;
        this.left = left;
        this.right = right;
        this.value = value;
    }
}

function make_node(oper: number, left: Node, right: Node | null = null): Node {
    return new Node(oper, left, right);
}

function make_leaf(oper: number, n: any): Node {
    return new Node(oper, null, null, n);
}

function expect(msg: string, s: number): void {
    if (tok === s) {
        gettok();
        return;
    }
    error(`${msg}: Expecting '${Tokens[s][TK_NAME]}', found '${Tokens[tok][TK_NAME]}'`);
}

function expr(p: number): Node | null {
    let x: Node | null = null;

    if (tok === tk_Lparen) {
        x = paren_expr();
    } else if ([tk_Sub, tk_Add].includes(tok)) {
        const op = (tok === tk_Sub ? tk_Negate : tk_Add);
        gettok();
        const node = expr(Tokens[tk_Negate][TK_PRECEDENCE]);
        x = (op === tk_Negate ? make_node(nd_Negate, node) : node);
    } else if (tok === tk_Not) {
        gettok();
        x = make_node(nd_Not, expr(Tokens[tk_Not][TK_PRECEDENCE]));
    } else if (tok === tk_Ident) {
        x = make_leaf(nd_Ident, tok_other);
        gettok();
    } else if (tok === tk_Integer) {
        x = make_leaf(nd_Integer, tok_other);
        gettok();
    } else {
        error(`Expecting a primary, found: ${Tokens[tok][TK_NAME]}`);
    }

    while (Tokens[tok][TK_IS_BINARY] && Tokens[tok][TK_PRECEDENCE] >= p) {
        const op = tok;
        gettok();
        let q = Tokens[op][TK_PRECEDENCE];
        if (!Tokens[op][TK_RIGHT_ASSOC]) {
            q += 1;
        }

        const node = expr(q);
        x = make_node(Tokens[op][TK_NODE], x, node);
    }

    return x;
}

function paren_expr(): Node {
    expect("paren_expr", tk_Lparen);
    const node = expr(0);
    expect("paren_expr", tk_Rparen);
    return node;
}

function stmt(): Node | null {
    let t: Node | null = null;

    if (tok === tk_If) {
        gettok();
        const e = paren_expr();
        const s = stmt();
        let s2: Node | null = null;
        if (tok === tk_Else) {
            gettok();
            s2 = stmt();
        }
        t = make_node(nd_If, e, make_node(nd_If, s, s2));
    } else if (tok === tk_Putc) {
        gettok();
        const e = paren_expr();
        t = make_node(nd_Prtc, e);
        expect("Putc", tk_Semi);
    } else if (tok === tk_Print) {
        gettok();
        expect("Print", tk_Lparen);
        while (true) {
            let e: Node;
            if (tok === tk_String) {
                e = make_node(nd_Prts, make_leaf(nd_String, tok_other));
                gettok();
            } else {
                e = make_node(nd_Prti, expr(0));
            }

            t = make_node(nd_Sequence, t, e);
            if (tok !== tk_Comma) {
                break;
            }
            gettok();
        }
        expect("Print", tk_Rparen);
        expect("Print", tk_Semi);
    } else if (tok === tk_Semi) {
        gettok();
    } else if (tok === tk_Ident) {
        const v = make_leaf(nd_Ident, tok_other);
        gettok();
        expect("assign", tk_Assign);
        const e = expr(0);
        t = make_node(nd_Assign, v, e);
        expect("assign", tk_Semi);
    } else if (tok === tk_While) {
        gettok();
        const e = paren_expr();
        const s = stmt();
        t = make_node(nd_While, e, s);
    } else if (tok === tk_Lbrace) {
        gettok();
        while (tok !== tk_Rbrace && tok !== tk_EOI) {
            t = make_node(nd_Sequence, t, stmt());
        }
        expect("Lbrace", tk_Rbrace);
    } else if (tok === tk_EOI) {
        // Do nothing
    } else {
        error(`Expecting start of statement, found: ${Tokens[tok][TK_NAME]}`);
    }

    return t;
}

function parse(): Node | null {
    let t: Node | null = null;
    gettok();
    while (true) {
        t = make_node(nd_Sequence, t, stmt());
        if (tok === tk_EOI || t === null) {
            break;
        }
    }
    return t;
}

function prt_ast(t: Node | null): void {
    if (t === null) {
        console.log(";");
    } else {
        process.stdout.write(Display_nodes[t.node_type].padEnd(14));
        if ([nd_Ident, nd_Integer].includes(t.node_type)) {
            console.log(`${t.value}`);
        } else if (t.node_type === nd_String) {
            console.log(`${t.value}`);
        } else {
            console.log("");
            prt_ast(t.left);
            prt_ast(t.right);
        }
    }
}

//*** main driver
const args = process.argv.slice(2);
const in_name = args.length > 0 ? args[0] : "rsc/input.txt";
try {
    input_lines = fs.readFileSync(in_name, "utf8").split(/\r?\n/);
} catch (e) {
    err_line = 0;
    err_col = 0;
    error(`Can't open ${in_name}`);
}

const t = parse();
prt_ast(t);

