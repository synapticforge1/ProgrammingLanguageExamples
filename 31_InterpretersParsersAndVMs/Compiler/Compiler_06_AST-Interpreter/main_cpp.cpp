// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cctype>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

enum NodeType {
    nd_Ident, nd_String, nd_Integer, nd_Sequence, nd_If, nd_Prtc, nd_Prts, nd_Prti, nd_While,
    nd_Assign, nd_Negate, nd_Not, nd_Mul, nd_Div, nd_Mod, nd_Add, nd_Sub, nd_Lss, nd_Leq,
    nd_Gtr, nd_Geq, nd_Eql, nd_Neq, nd_And, nd_Or
};

struct Tree {
    NodeType node_type;
    Tree *left = nullptr;
    Tree *right = nullptr;
    int value = 0;
};

// Ordered like the NodeType enum
static const char *const names[] = {
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
    "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
    "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or"
};

static std::ifstream source_fp;
static std::vector<std::string> string_pool;
static std::vector<std::string> global_names;
static std::vector<int> global_values;

[[noreturn]] static void error(const std::string &msg) {
    std::cout << "error: " << msg << "\n";
    std::exit(1);
}

static Tree *make_node(NodeType node_type, Tree *left, Tree *right) {
    Tree *t = new Tree;
    t->node_type = node_type;
    t->left = left;
    t->right = right;
    return t;
}

static Tree *make_leaf(NodeType node_type, int value) {
    Tree *t = new Tree;
    t->node_type = node_type;
    t->value = value;
    return t;
}

static int interp(Tree *x) {           /* interpret the parse tree */
    if (!x) return 0;
    switch (x->node_type) {
        case nd_Integer:  return x->value;
        case nd_Ident:    return global_values[x->value];
        case nd_String:   return x->value;

        case nd_Assign:   return global_values[x->left->value] = interp(x->right);
        case nd_Add:      return interp(x->left) +  interp(x->right);
        case nd_Sub:      return interp(x->left) -  interp(x->right);
        case nd_Mul:      return interp(x->left) *  interp(x->right);
        case nd_Div:      return interp(x->left) /  interp(x->right);
        case nd_Mod:      return interp(x->left) %  interp(x->right);
        case nd_Lss:      return interp(x->left) <  interp(x->right);
        case nd_Gtr:      return interp(x->left) >  interp(x->right);
        case nd_Leq:      return interp(x->left) <= interp(x->right);
        case nd_Geq:      return interp(x->left) >= interp(x->right);
        case nd_Eql:      return interp(x->left) == interp(x->right);
        case nd_Neq:      return interp(x->left) != interp(x->right);
        case nd_And:      return interp(x->left) && interp(x->right);
        case nd_Or:       return interp(x->left) || interp(x->right);
        case nd_Negate:   return -interp(x->left);
        case nd_Not:      return !interp(x->left);

        case nd_If:       if (interp(x->left))
                            interp(x->right->left);
                          else
                            interp(x->right->right);
                          return 0;

        case nd_While:    while (interp(x->left))
                            interp(x->right);
                          return 0;

        case nd_Prtc:     std::putchar(interp(x->left));
                          return 0;
        case nd_Prti:     std::printf("%d", interp(x->left));
                          return 0;
        case nd_Prts:     std::fputs(string_pool[interp(x->left)].c_str(), stdout);
                          return 0;

        case nd_Sequence: interp(x->left);
                          interp(x->right);
                          return 0;
    }
    error("interp: unknown tree type " + std::to_string(x->node_type));
}

static NodeType get_enum_value(const std::string &name) {
    for (int i = 0; i < 25; i++)
        if (name == names[i]) return (NodeType)i;
    error("Unknown token " + name);
}

static int fetch_string_offset(const std::string &st) {
    std::string s;
    for (size_t i = 1; i + 1 < st.size(); i++) {
        if (st[i] == '\\' && i + 2 < st.size() && st[i + 1] == 'n') {
            s += '\n';
            i++;
        } else if (st[i] == '\\' && i + 2 < st.size() && st[i + 1] == '\\') {
            s += '\\';
            i++;
        } else {
            s += st[i];
        }
    }
    for (size_t i = 0; i < string_pool.size(); ++i)
        if (string_pool[i] == s) return (int)i;
    string_pool.push_back(s);
    return (int)string_pool.size() - 1;
}

static int fetch_var_offset(const std::string &name) {
    for (size_t i = 0; i < global_names.size(); ++i)
        if (global_names[i] == name) return (int)i;
    global_names.push_back(name);
    global_values.push_back(0);
    return (int)global_names.size() - 1;
}

static Tree *load_ast() {
    std::string yytext;
    if (!std::getline(source_fp, yytext)) return nullptr;
    while (!yytext.empty() && std::isspace((unsigned char)yytext.back())) yytext.pop_back();

    // get first token
    size_t end = yytext.find(' ');
    std::string tok = yytext.substr(0, end);
    if (tok[0] == ';') return nullptr;
    NodeType node_type = get_enum_value(tok);

    // if there is extra data, get it
    if (end != std::string::npos) {
        size_t p = end;
        while (std::isspace((unsigned char)yytext[p])) ++p;
        std::string data = yytext.substr(p);
        int n = 0;
        switch (node_type) {
            case nd_Ident:   n = fetch_var_offset(data);  break;
            case nd_Integer: n = std::atoi(data.c_str()); break;
            case nd_String:  n = fetch_string_offset(data); break;
            default:         error("Unknown node type: " + data);
        }
        return make_leaf(node_type, n);
    }

    Tree *left  = load_ast();
    Tree *right = load_ast();
    return make_node(node_type, left, right);
}

int main(int argc, char *argv[]) {
    const char *fn = argc > 1 ? argv[1] : "rsc/input.txt";
    source_fp.open(fn);
    if (!source_fp) error(std::string("Can't open ") + fn);

    Tree *x = load_ast();
    interp(x);

    return 0;
}
