// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to read rsc/input.txt when no file is given and to print the address column as %4s. See ATTRIBUTION.md.
import core.stdc.stdlib : exit;

enum Node {
    Ident, String, Integer, Sequence, If, Prtc, Prts, Prti, While,
    Assign, Negate, Not, Mul, Div, Mod, Add, Sub, Lss, Leq,
    Gtr, Geq, Eql, Neq, And, Or
}

enum Op  : ubyte {  
    FETCH, STORE, PUSH, ADD, SUB, MUL, DIV, MOD, LT, GT, LE, GE, EQ, NE, AND,
    OR, NEG, NOT, JMP, JZ, PRTC, PRTS, PRTI, HALT
}

alias code = ubyte;

struct Tree {
    Node node_type;
    Tree* left;
    Tree* right;
    string value;
}

import std.stdio : File, writef, writefln;
File source_fp, dest_fp;
private int here;

code[] object_c;

string[] globals;
string[] string_pool;


struct _Atr {
    string enum_text;
    Node node_type;
    Op opcode;
}

enum Op NIL = cast(Op) 255;

_Atr[26] atr = [
    {"Identifier" , Node.Ident, NIL },
    {"String" , Node.String, NIL },
    {"Integer" , Node.Integer, NIL },
    {"Sequence" , Node.Sequence, NIL },
    {"If" , Node.If, NIL },
    {"Prtc" , Node.Prtc, NIL },
    {"Prts" , Node.Prts, NIL },
    {"Prti" , Node.Prti, NIL },
    {"While" , Node.While, NIL },
    {"Assign" , Node.Assign, NIL },
    {"Negate" , Node.Negate, Op.NEG},
    {"Not" , Node.Not, Op.NOT},
    {"Multiply" , Node.Mul, Op.MUL},
    {"Divide" , Node.Div, Op.DIV},
    {"Mod" , Node.Mod, Op.MOD},
    {"Add" , Node.Add, Op.ADD},
    {"Subtract" , Node.Sub, Op.SUB},
    {"Less" , Node.Lss, Op.LT },
    {"LessEqual" , Node.Leq, Op.LE },
    {"Greater" , Node.Gtr, Op.GT },
    {"GreaterEqual", Node.Geq, Op.GE },
    {"Equal" , Node.Eql, Op.EQ },
    {"NotEqual" , Node.Neq, Op.NE },
    {"And" , Node.And, Op.AND},
    {"Or" , Node.Or, Op.OR },
];

void error(Args ...)(const(char)[] fmt, Args list) {
    io.stderr.writefln("error: " ~ fmt , list);   
    exit(1);
}

Op type_to_op(Node type) {
    return atr[type].opcode;
}

Tree* make_node(Node node_type, Tree* left, Tree* right) {
    Tree* t = new Tree;
    t.node_type = node_type;
    t.left = left;
    t.right = right;
    return t;
}

Tree* make_leaf(Node node_type, string value) {
    Tree* t = new Tree;
    t.node_type = node_type;
    t.value = value;
    return t;
}

void emit_byte(int c) {
    object_c ~= cast(code) c;
    ++here;
}

import std.conv : bitCast, to;

void emit_int(int n) {
    foreach(v; n.bitCast!(code[4]))    
        emit_byte(v);
}

int hole() {
    int t = here;
    emit_int(0);
    return t;
}

void fix(int src, int dst) {
    int x = dst - src;
    object_c[src..src + 4] = bitCast!(code[4])(x);
    
}


int fetch_var_offset(const(char)[] id) {
    foreach (i, ref v; globals)
        if (id == v)
            return cast(int)i;
    
    globals ~= id.idup;
    return cast(int) globals.length - 1;
}

int fetch_string_offset(const(char)[] st) {
    foreach (i, v; string_pool) 
        if (st == v)
            return cast(int) i;
    
    string_pool ~= st.idup;
    return cast(int) string_pool.length - 1;
}

void code_gen(Tree* x) {
    int p1, p2, n;

    if (x == null) 
        return;

    // with saves a lot of typing, can be nested!
    with(Node)
    with(Op)
    switch (x.node_type) {
        case Ident:
            emit_byte(FETCH);
            n = fetch_var_offset(x.value);
            emit_int(n);
            break;
        case Integer:
            emit_byte(PUSH);
            emit_int(to!int(x.value));
            break;
        case String:
            emit_byte(PUSH);
            n = fetch_string_offset(x.value);
            emit_int(n);
            break;
        case Assign:
            n = fetch_var_offset(x.left.value);
            code_gen(x.right);
            emit_byte(STORE);
            emit_int(n);
            break;
        case If:
            code_gen(x.left);
            emit_byte(JZ);
            p1 = hole();
            code_gen(x.right.left);
            if (x.right.right != null) {
                emit_byte(JMP);
                p2 = hole();
            }
            fix(p1, here);
            if (x.right.right != null) {
                code_gen(x.right.right);
                fix(p2, here);
            }
            break;
        case While:
            p1 = here;
            code_gen(x.left);
            emit_byte(JZ);
            p2 = hole();
            code_gen(x.right);
            emit_byte(JMP);
            fix(hole(), p1);
            fix(p2, here);
            break;
        case Sequence:
            code_gen(x.left);
            code_gen(x.right);
            break;
        case Prtc:
            code_gen(x.left);
            emit_byte(PRTC);
            break;
        case Prti:
            code_gen(x.left);
            emit_byte(PRTI);
            break;
        case Prts:
            code_gen(x.left);
            emit_byte(PRTS);
            break;
        case Lss, Gtr, Leq, Geq, Eql, Neq,
        And, Or, Sub, Add, Div, Mul, Mod:
            code_gen(x.left);
            code_gen(x.right);
            emit_byte(type_to_op(x.node_type));
            break;
        case Negate, Not:
            code_gen(x.left);
            emit_byte(type_to_op(x.node_type));
            break;
        default:
            error("error in code generator - found %d, expecting operator\n ", x.node_type);
    }
}

void code_finish() {
    emit_byte(Op.HALT);
}

// mixin template()


import std.ascii : toLower;

void list_code() {
    Op inst;
    size_t pc;
    string toStr() {
        char[] s = inst.to!(char[]);
        foreach(ref ch; s)
            ch = toLower(ch);
        
        return s.idup;     
    }
    int getValue() {
        code[4] _c_ = object_c[pc..pc+4];
        return bitCast!(int)(_c_);    
    }

    dest_fp.writefln("Datasize: %s Strings: %s", globals.length, string_pool.length);
    foreach (v; string_pool)
        dest_fp.writefln("%s", v);

    
     
    outer:
    while(true) {
        dest_fp.writef("%4s ", pc);
        inst = cast(Op) object_c[pc];
        pc++;
        with(Op)
        switch(inst) {
            case FETCH, STORE: 
                dest_fp.writefln( toStr() ~ " [%s]", getValue());
                pc += int.sizeof; break;
            
            case PUSH : 
                dest_fp.writefln( "push  %s", getValue());
                pc += int.sizeof; break;
            case ADD, SUB, MUL, DIV, MOD, LT, GT, LE, GE, EQ, NE,
                AND, OR, NOT, NEG, PRTC, PRTI, PRTS : 
                dest_fp.writefln(toStr());  break;

            case JMP, JZ : 
                dest_fp.writefln("%-3s    (%s) %s", toStr(),
                getValue(), cast(int) pc + getValue());
                pc += int.sizeof; break;

            case HALT : dest_fp.writefln( "halt"); break outer;
            default: error("listcode:Unknown opcode %s", object_c[pc - 1]);
        }
    }
}

Node get_enum_value(string name) {
    foreach(ref val; atr) 
        if (val.enum_text == name) 
            return val.node_type;
        
    error("Unknown token %s\n ", name);
    assert(0);
}

string read_line() {
    string text = source_fp.readln();
    // remove newline that readln incldues.
    if (text.length > 0)
        return text[0 .. $ - 1];
    return null;
}

import std.string : stripRight;
import std.array : split;

Tree* load_ast() {
    string line = read_line();
    line = line.stripRight();
    auto len = line.length;

    auto fields = line.split();
    if (fields[0][0] == ';')
        return null;

    auto node_type = get_enum_value(fields[0]);
    string getData()
    {
        size_t i;
        if (fields[1][0] != '"')
            return fields[1];
        // hackery to not remove whitespace in strings
        for (; line[i] != '"'; i++)
        {
        }
        return line[i..$];
    }
    
    if(fields.length > 1)
        return make_leaf(node_type, getData());
    
    Tree* left = load_ast();
    Tree* right = load_ast();
    return make_node(node_type, left, right);
}

import io = std.stdio;
void init_io(File* fp, File std, in char[] mode, string fn) @safe
{
    if (fn.length == 0)
        *fp = std;
    else
        (*fp).open(fn, mode);
}

int main(string[] args) {
    auto argc = args.length;
    init_io(&source_fp, io.stdin, "r", argc > 1 ? args[1] : "rsc/input.txt");
    init_io(&dest_fp, io.stdout, "wb", argc > 2 ? args[2] : "");

    code_gen(load_ast());
    code_finish();
    list_code();
    return 0;
}
