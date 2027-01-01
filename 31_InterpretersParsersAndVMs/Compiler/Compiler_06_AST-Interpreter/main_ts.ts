// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given. It never ran (it used require and called fetch_var_offset and fetch_string_offset, which did not exist, divided as floats and returned booleans); it now reads the file in one go, defines them, truncates division toward zero and returns 0 or 1 for comparisons and logic.
// Changed (D99): added the missing case for GreaterEqual; a program that used >= ended with "unknown tree type".
import * as fs from 'fs';

type NodeType = 
    | 'nd_Ident' | 'nd_String' | 'nd_Integer' | 'nd_Sequence' | 'nd_If' | 'nd_Prtc' | 'nd_Prts' | 'nd_Prti' | 'nd_While'
    | 'nd_Assign' | 'nd_Negate' | 'nd_Not' | 'nd_Mul' | 'nd_Div' | 'nd_Mod' | 'nd_Add' | 'nd_Sub' | 'nd_Lss' | 'nd_Leq'
    | 'nd_Gtr' | 'nd_Geq' | 'nd_Eql' | 'nd_Neq' | 'nd_And' | 'nd_Or';

interface Tree {
    node_type: NodeType;
    left?: Tree;
    right?: Tree;
    value?: number;
}

const atr: { enum_text: string; node_type: NodeType; }[] = [
    { enum_text: "Identifier", node_type: 'nd_Ident' },
    { enum_text: "String", node_type: 'nd_String' },
    { enum_text: "Integer", node_type: 'nd_Integer' },
    { enum_text: "Sequence", node_type: 'nd_Sequence' },
    { enum_text: "If", node_type: 'nd_If' },
    { enum_text: "Prtc", node_type: 'nd_Prtc' },
    { enum_text: "Prts", node_type: 'nd_Prts' },
    { enum_text: "Prti", node_type: 'nd_Prti' },
    { enum_text: "While", node_type: 'nd_While' },
    { enum_text: "Assign", node_type: 'nd_Assign' },
    { enum_text: "Negate", node_type: 'nd_Negate' },
    { enum_text: "Not", node_type: 'nd_Not' },
    { enum_text: "Multiply", node_type: 'nd_Mul' },
    { enum_text: "Divide", node_type: 'nd_Div' },
    { enum_text: "Mod", node_type: 'nd_Mod' },
    { enum_text: "Add", node_type: 'nd_Add' },
    { enum_text: "Subtract", node_type: 'nd_Sub' },
    { enum_text: "Less", node_type: 'nd_Lss' },
    { enum_text: "LessEqual", node_type: 'nd_Leq' },
    { enum_text: "Greater", node_type: 'nd_Gtr' },
    { enum_text: "GreaterEqual", node_type: 'nd_Geq' },
    { enum_text: "Equal", node_type: 'nd_Eql' },
    { enum_text: "NotEqual", node_type: 'nd_Neq' },
    { enum_text: "And", node_type: 'nd_And' },
    { enum_text: "Or", node_type: 'nd_Or' },
];

let string_pool: string[] = [];
let global_names: string[] = [];
let global_values: number[] = [];

function error(fmt: string, ...args: any[]) {
    console.error(`error: ${fmt}`, ...args);
    process.exit(1);
}

function make_node(node_type: NodeType, left?: Tree, right?: Tree): Tree {
    return { node_type, left, right };
}

function make_leaf(node_type: NodeType, value: number): Tree {
    return { node_type, value };
}

function interp(x: Tree): number {
    if (!x) return 0;
    switch (x.node_type) {
        case 'nd_Integer': return x.value!;
        case 'nd_Ident': return global_values[x.value!];
        case 'nd_String': return x.value!;

        case 'nd_Assign': return global_values[x.left!.value!] = interp(x.right!);
        case 'nd_Add': return interp(x.left!) + interp(x.right!);
        case 'nd_Sub': return interp(x.left!) - interp(x.right!);
        case 'nd_Mul': return interp(x.left!) * interp(x.right!);
        case 'nd_Div': return Math.trunc(interp(x.left!) / interp(x.right!));
        case 'nd_Mod': return interp(x.left!) % interp(x.right!);
        case 'nd_Lss': return Number(interp(x.left!) < interp(x.right!));
        case 'nd_Gtr': return Number(interp(x.left!) > interp(x.right!));
        case 'nd_Leq': return Number(interp(x.left!) <= interp(x.right!));
        case 'nd_Geq': return Number(interp(x.left!) >= interp(x.right!));
        case 'nd_Eql': return Number(interp(x.left!) === interp(x.right!));
        case 'nd_Neq': return Number(interp(x.left!) !== interp(x.right!));
        case 'nd_And': return Number(interp(x.left!) && interp(x.right!));
        case 'nd_Or': return Number(interp(x.left!) || interp(x.right!));
        case 'nd_Negate': return -interp(x.left!);
        case 'nd_Not': return Number(!interp(x.left!));

        case 'nd_If':
            if (interp(x.left!)) {
                interp(x.right!.left!);
            } else {
                interp(x.right!.right!);
            }
            return 0;

        case 'nd_While':
            while (interp(x.left!)) {
                interp(x.right!);
            }
            return 0;

        case 'nd_Prtc':
            process.stdout.write(String.fromCharCode(interp(x.left!)));
            return 0;
        case 'nd_Prti':
            process.stdout.write(String(interp(x.left!)));
            return 0;
        case 'nd_Prts':
            process.stdout.write(string_pool[interp(x.left!)]);
            return 0;

        case 'nd_Sequence':
            interp(x.left!);
            interp(x.right!);
            return 0;

        default:
            error("interp: unknown tree type %s\n", x.node_type);
    }
    return 0;
}

let lines: string[] = [];
let line_no = 0;

function init_in(fn: string) {
    try {
        lines = fs.readFileSync(fn.length === 0 ? 0 : fn, 'utf8').split('\n');
    } catch (e) {
        error("Can't open %s\n", fn);
    }
}

function get_enum_value(name: string): NodeType {
    for (const entry of atr) {
        if (entry.enum_text === name) {
            return entry.node_type;
        }
    }
    error("Unknown token %s\n", name);
    return 'nd_Ident'; // Default return type
}

function read_line(): string | null {
    if (line_no >= lines.length) return null;
    return lines[line_no++];
}

function fetch_string_offset(st: string): number {
    const s = st.slice(1, -1).replace(/\\(n|\\)/g, (_m, c) => c === 'n' ? '\n' : '\\');
    let i = string_pool.indexOf(s);
    if (i < 0) {
        string_pool.push(s);
        i = string_pool.length - 1;
    }
    return i;
}

function fetch_var_offset(name: string): number {
    let i = global_names.indexOf(name);
    if (i < 0) {
        global_names.push(name);
        global_values.push(0);
        i = global_names.length - 1;
    }
    return i;
}

function load_ast(): Tree | null {
    const yytext = read_line();
    if (yytext === null) return null;

    const tok = yytext.trim().split(/\s+/)[0];

    if (tok[0] === ';') {
        return null;
    }
    const node_type = get_enum_value(tok);

    const extraData = yytext.trim().slice(tok.length).trim();
    if (extraData.length > 0) {
        let n: number = 0;
        switch (node_type) {
            case 'nd_Ident':
                n = fetch_var_offset(extraData);
                break;
            case 'nd_Integer':
                n = parseInt(extraData, 10);
                break;
            case 'nd_String':
                n = fetch_string_offset(extraData);
                break;
            default:
                error("Unknown node type: %s\n", extraData);
        }
        return make_leaf(node_type, n);
    }

    const left = load_ast();
    const right = load_ast();
    return make_node(node_type, left ?? undefined, right ?? undefined);
}

function main() {
    const args = process.argv.slice(2);
    init_in(args.length > 0 ? args[0] : "rsc/input.txt");

    const x = load_ast();
    interp(x!);
}

main();
