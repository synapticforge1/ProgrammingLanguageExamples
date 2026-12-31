// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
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

const int FETCH = 0;
const int STORE = 1;
const int PUSH = 2;
const int ADD = 3;
const int JMP = 18;
const int JZ = 19;
const int PRTC = 20;
const int PRTS = 21;
const int PRTI = 22;
const int HALT = 23;

const string[] NODE_NAMES = {
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign", "Negate", "Not",
    "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal",
    "NotEqual", "And", "Or"
};

// opcode for each node type (-1: none); binary operators are nodes 12..24, unary 10..11
const int[] NODE_OP = { -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 16, 17, 5, 6, 7, 3, 4, 8, 10, 9, 11, 12, 13, 14, 15 };

const string[] OP_NAMES = {
    "fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
    "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt"
};

class Tree {
    public int node_type;
    public Tree? left;
    public Tree? right;
    public string value;
    public Tree (int node_type, Tree? left, Tree? right, string value) {
        this.node_type = node_type;
        this.left = left;
        this.right = right;
        this.value = value;
    }
}

int[] code;
int ncode = 0;
string[] string_pool;
int nstrings = 0;
string[] globals;
int nglobals = 0;
string[] lines;
int line_pos = 0;

void fail (string msg) {
    print ("%s\n", msg);
    Process.exit (1);
}

void emit_byte (int x) {
    if (ncode == code.length) {
        code.resize (code.length * 2);
    }
    code[ncode] = x;
    ncode++;
}

void emit_word (int x) {
    for (int i = 0; i < 4; i++) {
        emit_byte ((x >> (8 * i)) & 0xff);
    }
}

void emit_word_at (int at, int n) {
    for (int i = 0; i < 4; i++) {
        code[at + i] = (n >> (8 * i)) & 0xff;
    }
}

int bytes_to_int (int at) {
    uint32 v = 0;
    for (int i = 0; i < 4; i++) {
        v |= ((uint32) code[at + i]) << (8 * i);
    }
    return (int) v;
}

int hole () {
    int t = ncode;
    emit_word (0);
    return t;
}

int fetch_var_offset (string name) {
    for (int i = 0; i < nglobals; i++) {
        if (globals[i] == name) {
            return i;
        }
    }
    if (nglobals == globals.length) {
        globals.resize (globals.length * 2);
    }
    globals[nglobals] = name;
    nglobals++;
    return nglobals - 1;
}

int fetch_string_offset (string s) {
    for (int i = 0; i < nstrings; i++) {
        if (string_pool[i] == s) {
            return i;
        }
    }
    if (nstrings == string_pool.length) {
        string_pool.resize (string_pool.length * 2);
    }
    string_pool[nstrings] = s;
    nstrings++;
    return nstrings - 1;
}

void code_gen (Tree? x) {
    if (x == null) {
        return;
    }
    switch (x.node_type) {
    case ND_IDENT:
        emit_byte (FETCH);
        emit_word (fetch_var_offset (x.value));
        break;
    case ND_INTEGER:
        emit_byte (PUSH);
        emit_word (int.parse (x.value));
        break;
    case ND_STRING:
        emit_byte (PUSH);
        emit_word (fetch_string_offset (x.value));
        break;
    case ND_ASSIGN:
        int n = fetch_var_offset (x.left.value);
        code_gen (x.right);
        emit_byte (STORE);
        emit_word (n);
        break;
    case ND_IF:
        code_gen (x.left);                 // expr
        emit_byte (JZ);                    // if false, jump
        int p1 = hole ();                  // make room for jump dest
        code_gen (x.right.left);           // if true statements
        int p2 = 0;
        if (x.right.right != null) {
            emit_byte (JMP);               // jump over else statements
            p2 = hole ();
        }
        emit_word_at (p1, ncode - p1);
        if (x.right.right != null) {
            code_gen (x.right.right);      // else statements
            emit_word_at (p2, ncode - p2);
        }
        break;
    case ND_WHILE:
        int q1 = ncode;
        code_gen (x.left);
        emit_byte (JZ);
        int q2 = hole ();
        code_gen (x.right);
        emit_byte (JMP);                   // jump back to the top
        emit_word (q1 - ncode);
        emit_word_at (q2, ncode - q2);
        break;
    case ND_SEQUENCE:
        code_gen (x.left);
        code_gen (x.right);
        break;
    case ND_PRTC:
        code_gen (x.left);
        emit_byte (PRTC);
        break;
    case ND_PRTI:
        code_gen (x.left);
        emit_byte (PRTI);
        break;
    case ND_PRTS:
        code_gen (x.left);
        emit_byte (PRTS);
        break;
    default:
        if (x.node_type == ND_NEGATE || x.node_type == ND_NOT) {
            code_gen (x.left);
            emit_byte (NODE_OP[x.node_type]);
        } else if (x.node_type > ND_NOT) {
            code_gen (x.left);
            code_gen (x.right);
            emit_byte (NODE_OP[x.node_type]);
        } else {
            fail ("error in code generator - found %d, expecting operator".printf (x.node_type));
        }
        break;
    }
}

void list_code () {
    print ("Datasize: %d Strings: %d\n", nglobals, nstrings);
    for (int i = 0; i < nstrings; i++) {
        print ("%s\n", string_pool[i]);
    }
    int pc = 0;
    while (pc < ncode) {
        print ("%4d ", pc);
        int op = code[pc];
        pc++;
        if (op == FETCH || op == STORE) {
            print ("%s [%d]\n", OP_NAMES[op], bytes_to_int (pc));
            pc += 4;
        } else if (op == PUSH) {
            print ("push  %d\n", bytes_to_int (pc));
            pc += 4;
        } else if (op == JMP) {
            print ("jmp    (%d) %d\n", bytes_to_int (pc), pc + bytes_to_int (pc));
            pc += 4;
        } else if (op == JZ) {
            print ("jz     (%d) %d\n", bytes_to_int (pc), pc + bytes_to_int (pc));
            pc += 4;
        } else if (op >= ADD && op <= HALT) {
            print ("%s\n", OP_NAMES[op]);
        } else {
            fail ("list_code: Unknown opcode %d".printf (op));
        }
    }
}

Tree? load_ast () {
    string line = "";
    if (line_pos < lines.length) {
        line = lines[line_pos].strip ();
        line_pos++;
    }
    int sp = line.index_of_char (' ');
    string name = sp < 0 ? line : line.substring (0, sp);
    if (name == ";") {
        return null;
    }
    int node_type = -1;
    for (int t = 0; t < 25; t++) {
        if (NODE_NAMES[t] == name) {
            node_type = t;
        }
    }
    if (node_type < 0) {
        fail ("Unknown token %s".printf (name));
    }
    if (sp >= 0) {
        return new Tree (node_type, null, null, line.substring (sp).chug ());
    }
    Tree? left = load_ast ();
    Tree? right = load_ast ();
    return new Tree (node_type, left, right, "");
}

void main (string[] args) {
    string in_name = args.length > 1 ? args[1] : "rsc/input.txt";
    string text;
    try {
        FileUtils.get_contents (in_name, out text);
    } catch (FileError e) {
        fail ("Can't open " + in_name);
        return;
    }
    code = new int[256];
    string_pool = new string[16];
    globals = new string[16];
    lines = text.split ("\n");
    Tree? root = load_ast ();
    code_gen (root);
    emit_byte (HALT);
    list_code ();
}
