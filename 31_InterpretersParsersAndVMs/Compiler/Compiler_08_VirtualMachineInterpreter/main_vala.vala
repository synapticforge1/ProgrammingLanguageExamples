// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
const int FETCH = 0;
const int STORE = 1;
const int PUSH = 2;
const int ADD = 3;
const int SUB = 4;
const int MUL = 5;
const int DIV = 6;
const int MOD = 7;
const int LT = 8;
const int GT = 9;
const int LE = 10;
const int GE = 11;
const int EQ = 12;
const int NE = 13;
const int AND = 14;
const int OR = 15;
const int NEG = 16;
const int NOT = 17;
const int JMP = 18;
const int JZ = 19;
const int PRTC = 20;
const int PRTS = 21;
const int PRTI = 22;
const int HALT = 23;
const int WORD_SIZE = 4;

const string[] NAMES = { "fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le",
    "ge", "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt" };

uint8[] code;
string[] string_pool;
StringBuilder output;

void fail (string msg) {
    print ("%s\n", msg);
    Process.exit (1);
}

void emit_word (int x) {
    uint32 u = (uint32) x;
    for (int i = 0; i < 4; i++) {
        code += (uint8) ((u >> (8 * i)) & 0xff);
    }
}

int bytes_to_int (int pc) {
    uint32 v = (uint32) code[pc] | ((uint32) code[pc + 1] << 8) | ((uint32) code[pc + 2] << 16) | ((uint32) code[pc + 3] << 24);
    return (int) v;
}

int pop (int[] stack, ref int sp) {
    sp--;
    return stack[sp];
}

void run_vm (int data_size) {
    int[] stack = new int[data_size + 1000];
    int sp = data_size + 1;  // the data sit at the bottom of the stack, as in main_py
    int pc = 0;
    while (true) {
        int op = code[pc];
        pc++;
        switch (op) {
        case FETCH:
            stack[sp] = stack[bytes_to_int (pc)]; sp++;
            pc += WORD_SIZE;
            break;
        case STORE:
            sp--;
            stack[bytes_to_int (pc)] = stack[sp];
            pc += WORD_SIZE;
            break;
        case PUSH:
            stack[sp] = bytes_to_int (pc); sp++;
            pc += WORD_SIZE;
            break;
        case ADD: stack[sp - 2] = stack[sp - 2] + stack[sp - 1]; sp--; break;
        case SUB: stack[sp - 2] = stack[sp - 2] - stack[sp - 1]; sp--; break;
        case MUL: stack[sp - 2] = stack[sp - 2] * stack[sp - 1]; sp--; break;
        // use C like division semantics
        case DIV: stack[sp - 2] = stack[sp - 2] / stack[sp - 1]; sp--; break;
        case MOD: stack[sp - 2] = stack[sp - 2] % stack[sp - 1]; sp--; break;
        case LT: stack[sp - 2] = stack[sp - 2] < stack[sp - 1] ? 1 : 0; sp--; break;
        case GT: stack[sp - 2] = stack[sp - 2] > stack[sp - 1] ? 1 : 0; sp--; break;
        case LE: stack[sp - 2] = stack[sp - 2] <= stack[sp - 1] ? 1 : 0; sp--; break;
        case GE: stack[sp - 2] = stack[sp - 2] >= stack[sp - 1] ? 1 : 0; sp--; break;
        case EQ: stack[sp - 2] = stack[sp - 2] == stack[sp - 1] ? 1 : 0; sp--; break;
        case NE: stack[sp - 2] = stack[sp - 2] != stack[sp - 1] ? 1 : 0; sp--; break;
        case AND: stack[sp - 2] = (stack[sp - 2] != 0 && stack[sp - 1] != 0) ? 1 : 0; sp--; break;
        case OR: stack[sp - 2] = (stack[sp - 2] != 0 || stack[sp - 1] != 0) ? 1 : 0; sp--; break;
        case NEG: stack[sp - 1] = -stack[sp - 1]; break;
        case NOT: stack[sp - 1] = stack[sp - 1] == 0 ? 1 : 0; break;
        case JMP: pc += bytes_to_int (pc); break;
        case JZ:
            if (pop (stack, ref sp) != 0) {
                pc += WORD_SIZE;
            } else {
                pc += bytes_to_int (pc);
            }
            break;
        case PRTC: output.append_c ((char) pop (stack, ref sp)); break;
        case PRTS: output.append (string_pool[pop (stack, ref sp)]); break;
        case PRTI: output.append (pop (stack, ref sp).to_string ()); break;
        case HALT: return;
        }
    }
}

string str_trans (string srce) {
    var dest = new StringBuilder ();
    int i = 0;
    while (i < srce.length) {
        if (srce[i] == '\\' && i + 1 < srce.length) {
            if (srce[i + 1] == 'n') {
                dest.append_c ('\n');
                i += 2;
            } else if (srce[i + 1] == '\\') {
                dest.append_c ('\\');
                i += 2;
            } else {
                dest.append_c (srce[i]);
                i++;
            }
        } else {
            dest.append_c (srce[i]);
            i++;
        }
    }
    return dest.str;
}

string[] fields (string line) {
    string[] result = {};
    foreach (unowned string w in line.split_set (" \t\r")) {
        if (w != "") {
            result += w;
        }
    }
    return result;
}

int load_code (string text) {
    string[] lines = text.split ("\n");
    int ln = 0;
    string first = lines[ln++];
    if (first.length == 0) {
        fail ("empty line");
    }
    string[] line_list = fields (first);
    int data_size = int.parse (line_list[1]);
    int n_strings = int.parse (line_list[3]);

    for (int i = 0; i < n_strings; i++) {
        string_pool += str_trans (lines[ln++].strip ().replace ("\"", ""));
    }

    for (; ln < lines.length; ln++) {
        string[] parts = fields (lines[ln]);
        if (parts.length == 0) {
            continue;
        }
        int offset = int.parse (parts[0]);
        string instr = parts[1];
        int opcode = -1;
        for (int k = 0; k < NAMES.length; k++) {
            if (NAMES[k] == instr) {
                opcode = k;
                break;
            }
        }
        if (opcode < 0) {
            fail ("Unknown instruction %s at %d".printf (instr, offset));
        }
        code += (uint8) opcode;
        if (opcode == JMP || opcode == JZ) {
            int p = int.parse (parts[3]);
            emit_word (p - (offset + 1));
        } else if (opcode == PUSH) {
            emit_word (int.parse (parts[2]));
        } else if (opcode == FETCH || opcode == STORE) {
            emit_word (int.parse (parts[2].replace ("[", "").replace ("]", "")));
        }
    }
    return data_size;
}

void main (string[] args) {
    string name = args.length > 1 ? args[1] : "rsc/input.txt";
    string text;
    try {
        FileUtils.get_contents (name, out text);
    } catch (FileError e) {
        fail ("Can't open %s".printf (name));
        return;
    }
    code = new uint8[0];
    string_pool = new string[0];
    output = new StringBuilder ();
    int data_size = load_code (text);
    run_vm (data_size);
    stdout.write (output.str.data);
}
