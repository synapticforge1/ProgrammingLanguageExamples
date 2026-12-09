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

let source_fp: fs.ReadStream | null = null;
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
        case 'nd_Div': return interp(x.left!) / interp(x.right!);
        case 'nd_Mod': return interp(x.left!) % interp(x.right!);
        case 'nd_Lss': return interp(x.left!) < interp(x.right!);
        case 'nd_Gtr': return interp(x.left!) > interp(x.right!);
        case 'nd_Leq': return interp(x.left!) <= interp(x.right!);
        case 'nd_Eql': return interp(x.left!) === interp(x.right!);
        case 'nd_Neq': return interp(x.left!) !== interp(x.right!);
        case 'nd_And': return interp(x.left!) && interp(x.right!);
        case 'nd_Or': return interp(x.left!) || interp(x.right!);
        case 'nd_Negate': return -interp(x.left!);
        case 'nd_Not': return !interp(x.left!);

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

function init_in(fn: string) {
    if (fn.length === 0) {
        source_fp = process.stdin;
    } else {
        source_fp = fs.createReadStream(fn);
        source_fp.on('error', () => error("Can't open %s\n", fn));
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

function read_line(): Promise<string | null> {
    return new Promise((resolve) => {
        let data = '';
        const reader = require('readline').createInterface({
            input: source_fp!,
            output: process.stdout,
            terminal: false
        });

        reader.on('line', (line: string) => {
            data += line + '\n';
        });

        reader.on('close', () => {
            resolve(data.trim() ? data : null);
        });
    });
}

async function load_ast(): Promise<Tree | null> {
    const yytext = await read_line();
    if (!yytext) return null;

    const tok = yytext.split(' ')[0];

    if (tok[0] === ';') {
        return null;
    }
    const node_type = get_enum_value(tok);

    const p = yytext.indexOf(tok) + tok.length;
    if (p < yytext.length) {
        let n: number;
        const extraData = yytext.slice(p).trim();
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

    const left = await load_ast();
    const right = await load_ast();
    return make_node(node_type, left, right);
}

async function main() {
    const args = process.argv.slice(2);
    init_in(args.length > 0 ? args[0] : "");

    const x = await load_ast();
    interp(x!);
}

main().catch(err => console.error(err));

