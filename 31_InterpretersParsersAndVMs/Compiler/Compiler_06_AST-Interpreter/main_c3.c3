// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::collections::list;
import libc;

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
String[25] names = {
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
    "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
    "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or"
};

struct Tree
{
    int node_type;
    Tree* left;
    Tree* right;
    int value;
}

List{String} string_pool;
List{String} global_names;
List{int} global_values;
String[] lines;
int line_no;
DString outbuf;

fn void fail(String msg)
{
    io::print(outbuf.str_view());
    io::printfn("error: %s", msg);
    io::stdout().flush()!!;
    libc::exit(1);
}

fn int b2i(bool b) => b ? 1 : 0;

fn int interp(Tree* x)          /* interpret the parse tree */
{
    if (!x) return 0;
    switch (x.node_type)
    {
        case ND_INTEGER: return x.value;
        case ND_IDENT: return global_values[x.value];
        case ND_STRING: return x.value;

        case ND_ASSIGN:
            int v = interp(x.right);
            global_values[x.left.value] = v;
            return v;
        case ND_ADD: return interp(x.left) + interp(x.right);
        case ND_SUB: return interp(x.left) - interp(x.right);
        case ND_MUL: return interp(x.left) * interp(x.right);
        case ND_DIV: return interp(x.left) / interp(x.right);
        case ND_MOD: return interp(x.left) % interp(x.right);
        case ND_LSS: return b2i(interp(x.left) < interp(x.right));
        case ND_GTR: return b2i(interp(x.left) > interp(x.right));
        case ND_LEQ: return b2i(interp(x.left) <= interp(x.right));
        case ND_GEQ: return b2i(interp(x.left) >= interp(x.right));
        case ND_EQL: return b2i(interp(x.left) == interp(x.right));
        case ND_NEQ: return b2i(interp(x.left) != interp(x.right));
        case ND_AND: return b2i(interp(x.left) != 0 && interp(x.right) != 0);
        case ND_OR: return b2i(interp(x.left) != 0 || interp(x.right) != 0);
        case ND_NEGATE: return -interp(x.left);
        case ND_NOT: return b2i(interp(x.left) == 0);

        case ND_IF:
            if (interp(x.left) != 0)
            {
                interp(x.right.left);
            }
            else
            {
                interp(x.right.right);
            }
            return 0;

        case ND_WHILE:
            while (interp(x.left) != 0)
            {
                interp(x.right);
            }
            return 0;

        case ND_PRTC:
            outbuf.append_char((char)interp(x.left));
            return 0;
        case ND_PRTI:
            outbuf.appendf("%d", interp(x.left));
            return 0;
        case ND_PRTS:
            outbuf.append(string_pool[interp(x.left)]);
            return 0;

        case ND_SEQUENCE:
            interp(x.left);
            interp(x.right);
            return 0;

        default:
            fail("interp: unknown tree type");
            return 0;
    }
}

fn int get_enum_value(String name)
{
    for (int i = 0; i < 25; i++)
    {
        if (names[i] == name) return i;
    }
    fail("Unknown token");
    return -1;
}

fn int fetch_string_offset(String st)
{
    DString sb;
    sb.tinit();
    for (usz i = 1; i + 1 < st.len; i++)
    {
        if (st[i] == '\\' && i + 2 < st.len && st[i + 1] == 'n')
        {
            sb.append_char('\n');
            i++;
        }
        else if (st[i] == '\\' && i + 2 < st.len && st[i + 1] == '\\')
        {
            sb.append_char('\\');
            i++;
        }
        else
        {
            sb.append_char(st[i]);
        }
    }
    String s = sb.copy_str(mem);
    foreach (i, p : string_pool)
    {
        if (p == s) return (int)i;
    }
    string_pool.push(s);
    return (int)string_pool.len() - 1;
}

fn int fetch_var_offset(String name)
{
    foreach (i, n : global_names)
    {
        if (n == name) return (int)i;
    }
    global_names.push(name);
    global_values.push(0);
    return (int)global_names.len() - 1;
}

fn Tree* load_ast()
{
    if (line_no >= lines.len) return null;
    String yytext = lines[line_no++].trim_right();

    // get first token
    usz sp = yytext.len;
    foreach (i, c : yytext)
    {
        if (c == ' ')
        {
            sp = (usz)i;
            break;
        }
    }
    String tok = yytext[:sp];
    if (tok[0] == ';') return null;
    int node_type = get_enum_value(tok);

    // if there is extra data, get it
    String p = sp < yytext.len ? yytext[sp..].trim() : "";
    Tree* t = mem::new(Tree);
    t.node_type = node_type;
    if (p.len > 0)
    {
        switch (node_type)
        {
            case ND_IDENT: t.value = fetch_var_offset(p);
            case ND_INTEGER: t.value = (int)p.to_int()!!;
            case ND_STRING: t.value = fetch_string_offset(p);
            default: fail("Unknown node type");
        }
        return t;
    }

    t.left = load_ast();
    t.right = load_ast();
    return t;
}

fn int main(String[] args)
{
    String fname = args.len > 1 ? args[1] : "rsc/input.txt";
    char[]? raw = file::load_temp(fname);
    if (catch raw)
    {
        fail("Can't open input");
        return 1;
    }
    outbuf.tinit();
    String text = (String)raw;
    lines = text.tsplit("\n");
    interp(load_ast());
    io::print(outbuf.str_view());
    return 0;
}
