// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to read rsc/input.txt. See ATTRIBUTION.md.
// Changed (D99): added the missing case for GreaterEqual; a program that used >= ended with "unknown tree type".
import std.stdio : write, writeln, File, readln;

// NodeType.
enum NT
{
    Ident,
    String,
    Integer,
    Sequence,
    If,
    Prtc,
    Prts,
    Prti,
    While,
    Assign,
    Negate,
    Not,
    Mul,
    Div,
    Mod,
    Add,
    Sub,
    Lss,
    Leq,
    Gtr,
    Geq,
    Eql,
    Neq,
    And,
    Or
}

struct Tree
{
    NT node_type;
    Tree* left;
    Tree* right;
    int value;
}

struct Attr
{
    string enum_text;
    NT node_type;
}

Attr[] atr = [
    {"Identifier", NT.Ident,}, {"String", NT.String,},
    {"Integer", NT.Integer,}, {"Sequence", NT.Sequence,},
    {"If", NT.If,}, {"Prtc", NT.Prtc,},
    {"Prts", NT.Prts,}, {"Prti", NT.Prti,},
    {"While", NT.While,}, {"Assign", NT.Assign,},
    {"Negate", NT.Negate,}, {"Not", NT.Not,},
    {"Multiply", NT.Mul,}, {"Divide", NT.Div,},
    {"Mod", NT.Mod,}, {"Add", NT.Add,},
    {"Subtract", NT.Sub,}, {"Less", NT.Lss,},
    {"LessEqual", NT.Leq,}, {"Greater", NT.Gtr,},
    {"GreaterEqual", NT.Geq,}, {"Equal", NT.Eql,},
    {"NotEqual", NT.Neq,}, {"And", NT.And,},
    {"Or", NT.Or,},
];

void error(Args...)(in char[] fmt, in Args args)
{
    import std.format : format;
    import core.stdc.stdlib : exit;

    auto buf = format(fmt, args);
    writeln("error: ", buf);
    exit(1);
}

NT getEnumValue(in char[] name)
{
    foreach (ref v; atr)
    {
        if (v.enum_text == name)
            return v.node_type;
    }
    error("Unknow token %s", name);
    return cast(NT)-1; // ok, error exits the program
}

import std.ascii : isWhite;

string[] string_pool;
string[] global_names;
int[] global_values;

Tree* makeNode(NT node_type, Tree* left, Tree* right)
{
    Tree* t = new Tree;
    t.node_type = node_type;
    t.left = left;
    t.right = right;
    return t;
}

Tree* makeLeaf(NT node_type, int value)
{
    Tree* t = new Tree;
    t.node_type = node_type;
    t.value = value;
    return t;
}

int interp(Tree* x)
{ // interpret the parse tree
    if (!x)
        return 0;

    switch (x.node_type)
    {
    case NT.Integer:
        return x.value;
    case NT.Ident:
        return global_values[x.value];
    case NT.String:
        return x.value;

    case NT.Assign:
        return global_values[x.left.value] = interp(x.right);
    case NT.Add:
        return interp(x.left) + interp(x.right);
    case NT.Sub:
        return interp(x.left) - interp(x.right);
    case NT.Mul:
        return interp(x.left) * interp(x.right);
    case NT.Div:
        return interp(x.left) / interp(x.right);
    case NT.Mod:
        return interp(x.left) % interp(x.right);
    case NT.Lss:
        return interp(x.left) < interp(x.right);
    case NT.Gtr:
        return interp(x.left) > interp(x.right);
    case NT.Leq:
        return interp(x.left) <= interp(x.right);
    case NT.Geq:
        return interp(x.left) >= interp(x.right);
    case NT.Eql:
        return interp(x.left) == interp(x.right);
    case NT.Neq:
        return interp(x.left) != interp(x.right);
    case NT.And:
        return interp(x.left) && interp(x.right);
    case NT.Or:
        return interp(x.left) || interp(x.right);
    case NT.Negate:
        return -(interp(x.left));
    case NT.Not:
        return !(interp(x.left));

    case NT.If:
        if (interp(x.left))
            interp(x.right.left);
        else
            interp(x.right.right);

        return 0;
    case NT.While:
        while (interp(x.left))
            interp(x.right);
        return 0;

    case NT.Prtc:
        write(cast(char) interp(x.left));
        return 0;
    case NT.Prti:
        write(interp(x.left));
        return 0;
    case NT.Prts:
        write(string_pool[interp(x.left)]);
        return 0;

    case NT.Sequence:
        interp(x.left);
        interp(x.right);
        return 0;

    default:
        error("interp: unknown tree type %d\n", x.node_type);
    }
    return 0;
}

int fetchStringOffset(string st)
{
    st = st[1 .. $ - 1]; // remove quotes
    string buf;
    auto len = st.length;
    foreach (ref i; 0 .. len)
    {

        if (st[i] == '\\' && (i + 1) < len)
        {
            if (st[i + 1] == 'n')
            {
                buf ~= '\n';
                i++;
            }
            else if (st[i + 1] == '\\')
            {
                buf ~= '\\';
                i++;
            }
        }
        else
        {
            buf ~= st[i];
        }
    }
    foreach (i, v; string_pool)
    {
        if (v == buf)
            return cast(int) i;
    }
    string_pool ~= buf;
    return cast(int) string_pool.length - 1;
}

int fetchVarOffset(string name)
{
    foreach (i, v; global_names)
    {
        if (v == name)
            return cast(int) i;
    }
    global_names ~= name;
    global_values ~= 0;
    return cast(int) global_names.length - 1;
}

import std.string : stripRight;
import std.array : split;
import std.conv : to;

Tree* loadAst()
{
    string line = input.readln();
    line = line.stripRight();

    auto fields = line.split();
    if (fields[0][0] == ';')
        return null;

    auto node_type = getEnumValue(fields[0]);

    string getData()
    {
        size_t i;
        if (fields[1][0] != '"')
            return fields[1];
        // hackery to not remove whitespace in strings
        for (; line[i] != '"'; i++)
        {
        } // remove quotes.
        return line[i .. $];
    }

    if (fields.length > 1)
    {
        int n;
        string data = getData();
        switch (node_type)
        {
        case NT.Ident:
            n = fetchVarOffset(data);
            break;
        case NT.Integer:
            n = to!int(data);
            break;
        case NT.String:
            n = fetchStringOffset(data);
            break;
        default:
            error("Unknown node type: %s\n", data);
        }
        return makeLeaf(node_type, n);
    }
    Tree* left = loadAst();
    Tree* right = loadAst();
    return makeNode(node_type, left, right);
}

File input;
void main(string[] args)
{
    if (args.length > 1)
        input = File(args[1], "r");
    else
        input = File("rsc/input.txt", "r");

    Tree* x = loadAst();
    interp(x);
}
