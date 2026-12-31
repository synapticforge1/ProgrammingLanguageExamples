// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Text;

const int nd_Ident = 0, nd_String = 1, nd_Integer = 2, nd_Sequence = 3, nd_If = 4, nd_Prtc = 5, nd_Prts = 6,
    nd_Prti = 7, nd_While = 8, nd_Assign = 9, nd_Negate = 10, nd_Not = 11, nd_Mul = 12, nd_Div = 13,
    nd_Mod = 14, nd_Add = 15, nd_Sub = 16, nd_Lss = 17, nd_Leq = 18, nd_Gtr = 19, nd_Geq = 20,
    nd_Eql = 21, nd_Neq = 22, nd_And = 23, nd_Or = 24;

// Ordered like the node type numbers above
string[] names = {
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
    "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
    "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or",
};

var stringPool = new List<string>();
var globalNames = new List<string>();
var globalValues = new List<int>();
var outBuf = new StringBuilder();
string[] lines = Array.Empty<string>();
int lineNo = 0;

var stdout = Console.OpenStandardOutput();
void Flush()
{
    var bytes = new UTF8Encoding(false).GetBytes(outBuf.ToString());
    stdout.Write(bytes, 0, bytes.Length);
    stdout.Flush();
}

void Error(string msg)
{
    outBuf.Append("error: " + msg + "\n");
    Flush();
    Environment.Exit(1);
}

Tree? MakeNode(int nodeType, Tree? left, Tree? right) => new Tree { NodeType = nodeType, Left = left, Right = right };

Tree? MakeLeaf(int nodeType, int value) => new Tree { NodeType = nodeType, Value = value };

int B2I(bool b) => b ? 1 : 0;

int Interp(Tree? x)            /* interpret the parse tree */
{
    if (x == null) return 0;
    switch (x.NodeType)
    {
        case nd_Integer: return x.Value;
        case nd_Ident: return globalValues[x.Value];
        case nd_String: return x.Value;

        case nd_Assign: return globalValues[x.Left!.Value] = Interp(x.Right);
        case nd_Add: return Interp(x.Left) + Interp(x.Right);
        case nd_Sub: return Interp(x.Left) - Interp(x.Right);
        case nd_Mul: return Interp(x.Left) * Interp(x.Right);
        case nd_Div: return Interp(x.Left) / Interp(x.Right);
        case nd_Mod: return Interp(x.Left) % Interp(x.Right);
        case nd_Lss: return B2I(Interp(x.Left) < Interp(x.Right));
        case nd_Gtr: return B2I(Interp(x.Left) > Interp(x.Right));
        case nd_Leq: return B2I(Interp(x.Left) <= Interp(x.Right));
        case nd_Geq: return B2I(Interp(x.Left) >= Interp(x.Right));
        case nd_Eql: return B2I(Interp(x.Left) == Interp(x.Right));
        case nd_Neq: return B2I(Interp(x.Left) != Interp(x.Right));
        case nd_And: return B2I(Interp(x.Left) != 0 && Interp(x.Right) != 0);
        case nd_Or: return B2I(Interp(x.Left) != 0 || Interp(x.Right) != 0);
        case nd_Negate: return -Interp(x.Left);
        case nd_Not: return B2I(Interp(x.Left) == 0);

        case nd_If:
            if (Interp(x.Left) != 0)
                Interp(x.Right!.Left);
            else
                Interp(x.Right!.Right);
            return 0;

        case nd_While:
            while (Interp(x.Left) != 0)
                Interp(x.Right);
            return 0;

        case nd_Prtc:
            outBuf.Append((char)Interp(x.Left));
            return 0;
        case nd_Prti:
            outBuf.Append(Interp(x.Left));
            return 0;
        case nd_Prts:
            outBuf.Append(stringPool[Interp(x.Left)]);
            return 0;

        case nd_Sequence:
            Interp(x.Left);
            Interp(x.Right);
            return 0;

        default:
            Error("interp: unknown tree type " + x.NodeType);
            return 0;
    }
}

int GetEnumValue(string name)
{
    int i = Array.IndexOf(names, name);
    if (i < 0) Error("Unknown token " + name);
    return i;
}

int FetchStringOffset(string st)
{
    var sb = new StringBuilder();
    for (int i = 1; i < st.Length - 1; i++)
    {
        if (st[i] == '\\' && i + 2 < st.Length && st[i + 1] == 'n') { sb.Append('\n'); i++; }
        else if (st[i] == '\\' && i + 2 < st.Length && st[i + 1] == '\\') { sb.Append('\\'); i++; }
        else sb.Append(st[i]);
    }
    string s = sb.ToString();
    int idx = stringPool.IndexOf(s);
    if (idx < 0)
    {
        stringPool.Add(s);
        idx = stringPool.Count - 1;
    }
    return idx;
}

int FetchVarOffset(string name)
{
    int i = globalNames.IndexOf(name);
    if (i < 0)
    {
        globalNames.Add(name);
        globalValues.Add(0);
        i = globalNames.Count - 1;
    }
    return i;
}

Tree? LoadAst()
{
    if (lineNo >= lines.Length) return null;
    string yytext = lines[lineNo++].TrimEnd();

    // get first token
    string tok = yytext.Split(' ')[0];
    if (tok[0] == ';') return null;
    int nodeType = GetEnumValue(tok);

    // if there is extra data, get it
    string p = yytext.Substring(tok.Length).Trim();
    if (p.Length > 0)
    {
        int n = 0;
        switch (nodeType)
        {
            case nd_Ident: n = FetchVarOffset(p); break;
            case nd_Integer: n = int.Parse(p); break;
            case nd_String: n = FetchStringOffset(p); break;
            default: Error("Unknown node type: " + p); break;
        }
        return MakeLeaf(nodeType, n);
    }

    Tree? left = LoadAst();
    Tree? right = LoadAst();
    return MakeNode(nodeType, left, right);
}

string fn = args.Length > 0 ? args[0] : "rsc/input.txt";
try
{
    lines = File.ReadAllLines(fn);
}
catch (Exception)
{
    Error("Can't open " + fn);
}
Interp(LoadAst());
Flush();

class Tree
{
    public int NodeType;
    public Tree? Left;
    public Tree? Right;
    public int Value;
}
