// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int ND_IDENT = 0;
const int ND_STRING = 1;
const int ND_INTEGER = 2;
const int ND_SEQUENCE = 3;
const int ND_IF = 4;
const int ND_PRTC = 5;
const int ND_PRTS = 6;
const int ND_PRTI = 7;
const int ND_WHILE = 8;
const int ND_ASSIGN = 9;
const int ND_NEGATE = 10;
const int ND_NOT = 11;
const int ND_MUL = 12;
const int ND_DIV = 13;
const int ND_MOD = 14;
const int ND_ADD = 15;
const int ND_SUB = 16;
const int ND_LSS = 17;
const int ND_LEQ = 18;
const int ND_GTR = 19;
const int ND_GEQ = 20;
const int ND_EQL = 21;
const int ND_NEQ = 22;
const int ND_AND = 23;
const int ND_OR = 24;

// Ordered like the node type numbers above
const string[] NAMES = {
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
    "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
    "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or"
};

class Tree {
    public int node_type;
    public Tree? left;
    public Tree? right;
    public int value;
    public Tree (int node_type, Tree? left, Tree? right, int value) {
        this.node_type = node_type;
        this.left = left;
        this.right = right;
        this.value = value;
    }
}

string[] string_pool;
string[] global_names;
int[] global_values;
string[] lines;
int line_no = 0;
StringBuilder outbuf;

void fail (string msg) {
    stdout.printf ("%s", outbuf.str);
    stdout.printf ("error: %s\n", msg);
    Process.exit (1);
}

int b2i (bool b) {
    return b ? 1 : 0;
}

int interp (Tree? x) {          /* interpret the parse tree */
    if (x == null) return 0;
    switch (x.node_type) {
    case ND_INTEGER: return x.value;
    case ND_IDENT: return global_values[x.value];
    case ND_STRING: return x.value;

    case ND_ASSIGN:
        int v = interp (x.right);
        global_values[x.left.value] = v;
        return v;
    case ND_ADD: return interp (x.left) + interp (x.right);
    case ND_SUB: return interp (x.left) - interp (x.right);
    case ND_MUL: return interp (x.left) * interp (x.right);
    case ND_DIV: return interp (x.left) / interp (x.right);
    case ND_MOD: return interp (x.left) % interp (x.right);
    case ND_LSS: return b2i (interp (x.left) < interp (x.right));
    case ND_GTR: return b2i (interp (x.left) > interp (x.right));
    case ND_LEQ: return b2i (interp (x.left) <= interp (x.right));
    case ND_GEQ: return b2i (interp (x.left) >= interp (x.right));
    case ND_EQL: return b2i (interp (x.left) == interp (x.right));
    case ND_NEQ: return b2i (interp (x.left) != interp (x.right));
    case ND_AND: return b2i (interp (x.left) != 0 && interp (x.right) != 0);
    case ND_OR: return b2i (interp (x.left) != 0 || interp (x.right) != 0);
    case ND_NEGATE: return -interp (x.left);
    case ND_NOT: return b2i (interp (x.left) == 0);

    case ND_IF:
        if (interp (x.left) != 0)
            interp (x.right.left);
        else
            interp (x.right.right);
        return 0;

    case ND_WHILE:
        while (interp (x.left) != 0)
            interp (x.right);
        return 0;

    case ND_PRTC:
        outbuf.append_c ((char) interp (x.left));
        return 0;
    case ND_PRTI:
        outbuf.append (interp (x.left).to_string ());
        return 0;
    case ND_PRTS:
        outbuf.append (string_pool[interp (x.left)]);
        return 0;

    case ND_SEQUENCE:
        interp (x.left);
        interp (x.right);
        return 0;

    default:
        fail ("interp: unknown tree type %d".printf (x.node_type));
        return 0;
    }
}

int get_enum_value (string name) {
    for (int i = 0; i < NAMES.length; i++)
        if (NAMES[i] == name) return i;
    fail ("Unknown token " + name);
    return -1;
}

int fetch_string_offset (string st) {
    var sb = new StringBuilder ();
    for (int i = 1; i < st.length - 1; i++) {
        if (st[i] == '\\' && i + 2 < st.length && st[i + 1] == 'n') {
            sb.append_c ('\n');
            i++;
        } else if (st[i] == '\\' && i + 2 < st.length && st[i + 1] == '\\') {
            sb.append_c ('\\');
            i++;
        } else {
            sb.append_c (st[i]);
        }
    }
    string s = sb.str;
    for (int i = 0; i < string_pool.length; i++)
        if (string_pool[i] == s) return i;
    string_pool += s;
    return string_pool.length - 1;
}

int fetch_var_offset (string name) {
    for (int i = 0; i < global_names.length; i++)
        if (global_names[i] == name) return i;
    global_names += name;
    global_values += 0;
    return global_names.length - 1;
}

Tree? load_ast () {
    if (line_no >= lines.length) return null;
    string yytext = lines[line_no++].chomp ();

    // get first token
    int sp = yytext.index_of_char (' ');
    string tok = sp < 0 ? yytext : yytext.substring (0, sp);
    if (tok.get_char (0) == ';') return null;
    int node_type = get_enum_value (tok);

    // if there is extra data, get it
    string p = sp < 0 ? "" : yytext.substring (sp).strip ();
    if (p.length > 0) {
        int n = 0;
        switch (node_type) {
        case ND_IDENT: n = fetch_var_offset (p); break;
        case ND_INTEGER: n = int.parse (p); break;
        case ND_STRING: n = fetch_string_offset (p); break;
        default: fail ("Unknown node type: " + p); break;
        }
        return new Tree (node_type, null, null, n);
    }

    Tree? left = load_ast ();
    Tree? right = load_ast ();
    return new Tree (node_type, left, right, 0);
}

void main (string[] args) {
    outbuf = new StringBuilder ();
    string_pool = new string[0];
    global_names = new string[0];
    global_values = new int[0];
    string fn = args.length > 1 ? args[1] : "rsc/input.txt";
    string text;
    try {
        FileUtils.get_contents (fn, out text);
    } catch (FileError e) {
        fail ("Can't open " + fn);
        return;
    }
    lines = text.split ("\n");
    interp (load_ast ());
    stdout.printf ("%s", outbuf.str);
}
