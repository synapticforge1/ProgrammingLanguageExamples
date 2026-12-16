// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require('fs');

const nd_Ident = 0, nd_String = 1, nd_Integer = 2, nd_Sequence = 3, nd_If = 4, nd_Prtc = 5, nd_Prts = 6,
    nd_Prti = 7, nd_While = 8, nd_Assign = 9, nd_Negate = 10, nd_Not = 11, nd_Mul = 12, nd_Div = 13,
    nd_Mod = 14, nd_Add = 15, nd_Sub = 16, nd_Lss = 17, nd_Leq = 18, nd_Gtr = 19, nd_Geq = 20,
    nd_Eql = 21, nd_Neq = 22, nd_And = 23, nd_Or = 24;

// Ordered like the node type numbers above
const names = [
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
    "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
    "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or",
];

const string_pool = [];
const global_names = [];
const global_values = [];
let lines = [];
let line_no = 0;
let out = '';

function error(msg) {
    process.stdout.write(out + `error: ${msg}\n`);
    process.exit(1);
}

function make_node(node_type, left, right) {
    return { node_type, left, right, value: 0 };
}

function make_leaf(node_type, value) {
    return { node_type, left: null, right: null, value };
}

function interp(x) {           /* interpret the parse tree */
    if (!x) return 0;
    switch (x.node_type) {
        case nd_Integer: return x.value;
        case nd_Ident:   return global_values[x.value];
        case nd_String:  return x.value;

        case nd_Assign:  return global_values[x.left.value] = interp(x.right);
        case nd_Add:     return (interp(x.left) + interp(x.right)) | 0;
        case nd_Sub:     return (interp(x.left) - interp(x.right)) | 0;
        case nd_Mul:     return Math.imul(interp(x.left), interp(x.right));
        case nd_Div:     return (interp(x.left) / interp(x.right)) | 0;
        case nd_Mod:     return (interp(x.left) % interp(x.right)) | 0;
        case nd_Lss:     return interp(x.left) <  interp(x.right) ? 1 : 0;
        case nd_Gtr:     return interp(x.left) >  interp(x.right) ? 1 : 0;
        case nd_Leq:     return interp(x.left) <= interp(x.right) ? 1 : 0;
        case nd_Geq:     return interp(x.left) >= interp(x.right) ? 1 : 0;
        case nd_Eql:     return interp(x.left) == interp(x.right) ? 1 : 0;
        case nd_Neq:     return interp(x.left) != interp(x.right) ? 1 : 0;
        case nd_And:     return interp(x.left) && interp(x.right) ? 1 : 0;
        case nd_Or:      return interp(x.left) || interp(x.right) ? 1 : 0;
        case nd_Negate:  return -interp(x.left);
        case nd_Not:     return interp(x.left) ? 0 : 1;

        case nd_If:      if (interp(x.left))
                             interp(x.right.left);
                         else
                             interp(x.right.right);
                         return 0;

        case nd_While:   while (interp(x.left))
                             interp(x.right);
                         return 0;

        case nd_Prtc:    out += String.fromCharCode(interp(x.left));
                         return 0;
        case nd_Prti:    out += String(interp(x.left));
                         return 0;
        case nd_Prts:    out += string_pool[interp(x.left)];
                         return 0;

        case nd_Sequence: interp(x.left);
                          interp(x.right);
                          return 0;

        default:         error(`interp: unknown tree type ${x.node_type}`);
    }
    return 0;
}

function get_enum_value(name) {
    const i = names.indexOf(name);
    if (i < 0) error(`Unknown token ${name}`);
    return i;
}

function fetch_string_offset(st) {
    const s = st.slice(1, -1).replace(/\\(n|\\)/g, (_m, c) => c === 'n' ? '\n' : '\\');
    let i = string_pool.indexOf(s);
    if (i < 0) {
        string_pool.push(s);
        i = string_pool.length - 1;
    }
    return i;
}

function fetch_var_offset(name) {
    let i = global_names.indexOf(name);
    if (i < 0) {
        global_names.push(name);
        global_values.push(0);
        i = global_names.length - 1;
    }
    return i;
}

function load_ast() {
    if (line_no >= lines.length) return null;
    const yytext = lines[line_no++].trimEnd();

    // get first token
    const tok = yytext.split(' ')[0];
    if (tok[0] === ';') return null;
    const node_type = get_enum_value(tok);

    // if there is extra data, get it
    const p = yytext.slice(tok.length).trim();
    if (p.length > 0) {
        let n = 0;
        switch (node_type) {
            case nd_Ident:   n = fetch_var_offset(p); break;
            case nd_Integer: n = parseInt(p, 10); break;
            case nd_String:  n = fetch_string_offset(p); break;
            default:         error(`Unknown node type: ${p}`);
        }
        return make_leaf(node_type, n);
    }

    const left = load_ast();
    const right = load_ast();
    return make_node(node_type, left, right);
}

const fn = process.argv.length > 2 ? process.argv[2] : 'input.txt';
try {
    lines = fs.readFileSync(fn, 'utf8').split('\n');
} catch (e) {
    error(`Can't open ${fn}`);
}
interp(load_ast());
process.stdout.write(out);
