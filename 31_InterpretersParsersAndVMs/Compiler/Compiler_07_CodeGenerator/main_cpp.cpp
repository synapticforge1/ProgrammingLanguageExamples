// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <map>
#include <memory>
#include <string>
#include <vector>

enum NodeType {
    nd_Ident, nd_String, nd_Integer, nd_Sequence, nd_If, nd_Prtc, nd_Prts, nd_Prti, nd_While,
    nd_Assign, nd_Negate, nd_Not, nd_Mul, nd_Div, nd_Mod, nd_Add, nd_Sub, nd_Lss, nd_Leq,
    nd_Gtr, nd_Geq, nd_Eql, nd_Neq, nd_And, nd_Or
};

enum Op {
    FETCH, STORE, PUSH, ADD, SUB, MUL, DIV, MOD, LT, GT, LE, GE, EQ, NE, AND,
    OR, NEG, NOT, JMP, JZ, PRTC, PRTS, PRTI, HALT
};

static const std::map<std::string, NodeType> all_syms = {
    {"Identifier", nd_Ident}, {"String", nd_String}, {"Integer", nd_Integer},
    {"Sequence", nd_Sequence}, {"If", nd_If}, {"Prtc", nd_Prtc}, {"Prts", nd_Prts},
    {"Prti", nd_Prti}, {"While", nd_While}, {"Assign", nd_Assign}, {"Negate", nd_Negate},
    {"Not", nd_Not}, {"Multiply", nd_Mul}, {"Divide", nd_Div}, {"Mod", nd_Mod},
    {"Add", nd_Add}, {"Subtract", nd_Sub}, {"Less", nd_Lss}, {"LessEqual", nd_Leq},
    {"Greater", nd_Gtr}, {"GreaterEqual", nd_Geq}, {"Equal", nd_Eql}, {"NotEqual", nd_Neq},
    {"And", nd_And}, {"Or", nd_Or}};

static const std::map<NodeType, Op> operators = {
    {nd_Lss, LT}, {nd_Gtr, GT}, {nd_Leq, LE}, {nd_Geq, GE}, {nd_Eql, EQ}, {nd_Neq, NE},
    {nd_And, AND}, {nd_Or, OR}, {nd_Sub, SUB}, {nd_Add, ADD}, {nd_Div, DIV}, {nd_Mul, MUL},
    {nd_Mod, MOD}};

static const std::map<NodeType, Op> unary_operators = {{nd_Negate, NEG}, {nd_Not, NOT}};

static const char *op_names[] = {"fetch", "store", "push", "add", "sub", "mul", "div", "mod",
    "lt", "gt", "le", "ge", "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc",
    "prts", "prti", "halt"};

struct Node {
    NodeType node_type;
    std::unique_ptr<Node> left, right;
    std::string value;
};

static std::vector<uint8_t> code;
static std::vector<std::string> string_pool;
static std::vector<std::string> globals;
static std::ifstream input_file;

static void error(const std::string &msg) {
    std::cout << msg << "\n";
    exit(1);
}

static void emit_byte(int x) { code.push_back((uint8_t)x); }

static void emit_word_at(size_t at, int n) {
    for (int i = 0; i < 4; i++) code[at + i] = (uint8_t)((uint32_t)n >> (8 * i));
}

static void emit_word(int x) {
    for (int i = 0; i < 4; i++) code.push_back((uint8_t)((uint32_t)x >> (8 * i)));
}

static int bytes_to_int(size_t at) {
    uint32_t v = 0;
    for (int i = 0; i < 4; i++) v |= (uint32_t)code[at + i] << (8 * i);
    return (int)v;
}

static size_t hole() {
    size_t t = code.size();
    emit_word(0);
    return t;
}

static int fetch_var_offset(const std::string &name) {
    for (size_t i = 0; i < globals.size(); i++)
        if (globals[i] == name) return (int)i;
    globals.push_back(name);
    return (int)globals.size() - 1;
}

static int fetch_string_offset(const std::string &s) {
    for (size_t i = 0; i < string_pool.size(); i++)
        if (string_pool[i] == s) return (int)i;
    string_pool.push_back(s);
    return (int)string_pool.size() - 1;
}

static void code_gen(const Node *x) {
    if (x == nullptr) return;
    switch (x->node_type) {
    case nd_Ident:
        emit_byte(FETCH);
        emit_word(fetch_var_offset(x->value));
        break;
    case nd_Integer:
        emit_byte(PUSH);
        emit_word(std::stoi(x->value));
        break;
    case nd_String:
        emit_byte(PUSH);
        emit_word(fetch_string_offset(x->value));
        break;
    case nd_Assign: {
        int n = fetch_var_offset(x->left->value);
        code_gen(x->right.get());
        emit_byte(STORE);
        emit_word(n);
        break;
    }
    case nd_If: {
        code_gen(x->left.get());           // expr
        emit_byte(JZ);                     // if false, jump
        size_t p1 = hole();                // make room for jump dest
        code_gen(x->right->left.get());    // if true statements
        size_t p2 = 0;
        if (x->right->right) {
            emit_byte(JMP);                // jump over else statements
            p2 = hole();
        }
        emit_word_at(p1, (int)(code.size() - p1));
        if (x->right->right) {
            code_gen(x->right->right.get()); // else statements
            emit_word_at(p2, (int)(code.size() - p2));
        }
        break;
    }
    case nd_While: {
        size_t p1 = code.size();
        code_gen(x->left.get());
        emit_byte(JZ);
        size_t p2 = hole();
        code_gen(x->right.get());
        emit_byte(JMP);                    // jump back to the top
        emit_word((int)p1 - (int)code.size());
        emit_word_at(p2, (int)(code.size() - p2));
        break;
    }
    case nd_Sequence:
        code_gen(x->left.get());
        code_gen(x->right.get());
        break;
    case nd_Prtc:
        code_gen(x->left.get());
        emit_byte(PRTC);
        break;
    case nd_Prti:
        code_gen(x->left.get());
        emit_byte(PRTI);
        break;
    case nd_Prts:
        code_gen(x->left.get());
        emit_byte(PRTS);
        break;
    default:
        if (operators.count(x->node_type)) {
            code_gen(x->left.get());
            code_gen(x->right.get());
            emit_byte(operators.at(x->node_type));
        } else if (unary_operators.count(x->node_type)) {
            code_gen(x->left.get());
            emit_byte(unary_operators.at(x->node_type));
        } else {
            error("error in code generator - found " + std::to_string(x->node_type) + ", expecting operator");
        }
    }
}

static void list_code() {
    printf("Datasize: %d Strings: %d\n", (int)globals.size(), (int)string_pool.size());
    for (const auto &s : string_pool) printf("%s\n", s.c_str());
    size_t pc = 0;
    while (pc < code.size()) {
        printf("%4d ", (int)pc);
        int op = code[pc++];
        switch (op) {
        case FETCH: printf("fetch [%d]\n", bytes_to_int(pc)); pc += 4; break;
        case STORE: printf("store [%d]\n", bytes_to_int(pc)); pc += 4; break;
        case PUSH:  printf("push  %d\n", bytes_to_int(pc)); pc += 4; break;
        case JMP:   printf("jmp    (%d) %d\n", bytes_to_int(pc), (int)pc + bytes_to_int(pc)); pc += 4; break;
        case JZ:    printf("jz     (%d) %d\n", bytes_to_int(pc), (int)pc + bytes_to_int(pc)); pc += 4; break;
        default:
            if (op >= ADD && op <= HALT) printf("%s\n", op_names[op]);
            else error("list_code: Unknown opcode " + std::to_string(op));
        }
    }
}

static std::unique_ptr<Node> load_ast() {
    std::string line;
    std::getline(input_file, line);
    while (!line.empty() && isspace((unsigned char)line.back())) line.pop_back();
    size_t sp = line.find(' ');
    std::string text = line.substr(0, sp);
    if (text == ";") return nullptr;
    auto it = all_syms.find(text);
    if (it == all_syms.end()) error("Unknown token " + text);
    auto n = std::make_unique<Node>();
    n->node_type = it->second;
    if (sp != std::string::npos) {
        size_t v = line.find_first_not_of(' ', sp);
        n->value = line.substr(v);
        return n;
    }
    n->left = load_ast();
    n->right = load_ast();
    return n;
}

int main(int argc, char *argv[]) {
    const char *fn = argc > 1 ? argv[1] : "rsc/input.txt";
    input_file.open(fn);
    if (!input_file) error(std::string("Can't open ") + fn);
    auto n = load_ast();
    code_gen(n.get());
    emit_byte(HALT);
    list_code();
    return 0;
}
