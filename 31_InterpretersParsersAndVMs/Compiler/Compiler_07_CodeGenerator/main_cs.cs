// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

const int FETCH = 0, STORE = 1, PUSH = 2, ADD = 3, SUB = 4, MUL = 5, DIV = 6, MOD = 7, LT = 8, GT = 9,
    LE = 10, GE = 11, EQ = 12, NE = 13, AND = 14, OR = 15, NEG = 16, NOT = 17, JMP = 18, JZ = 19,
    PRTC = 20, PRTS = 21, PRTI = 22, HALT = 23;

var allSyms = new Dictionary<string, string> {
    ["Identifier"] = "Ident", ["String"] = "String", ["Integer"] = "Integer", ["Sequence"] = "Sequence",
    ["If"] = "If", ["Prtc"] = "Prtc", ["Prts"] = "Prts", ["Prti"] = "Prti", ["While"] = "While",
    ["Assign"] = "Assign", ["Negate"] = "Negate", ["Not"] = "Not", ["Multiply"] = "Mul",
    ["Divide"] = "Div", ["Mod"] = "Mod", ["Add"] = "Add", ["Subtract"] = "Sub", ["Less"] = "Lss",
    ["LessEqual"] = "Leq", ["Greater"] = "Gtr", ["GreaterEqual"] = "Geq", ["Equal"] = "Eql",
    ["NotEqual"] = "Neq", ["And"] = "And", ["Or"] = "Or"
};

var operators = new Dictionary<string, int> {
    ["Lss"] = LT, ["Gtr"] = GT, ["Leq"] = LE, ["Geq"] = GE, ["Eql"] = EQ, ["Neq"] = NE,
    ["And"] = AND, ["Or"] = OR, ["Sub"] = SUB, ["Add"] = ADD, ["Div"] = DIV, ["Mul"] = MUL, ["Mod"] = MOD
};

var unaryOperators = new Dictionary<string, int> { ["Negate"] = NEG, ["Not"] = NOT };

string[] opNames = { "fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
    "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt" };

var code = new List<byte>();
var stringPool = new List<string>();
var globals = new List<string>();

var fileName = args.Length > 0 ? args[0] : "rsc/input.txt";
if (!File.Exists(fileName)) Fail("Can't open " + fileName);
var inputLines = File.ReadAllLines(fileName);
var inputPos = 0;

var tree = LoadAst();
CodeGen(tree);
code.Add(HALT);
ListCode();
return;

void Fail(string msg)
{
    Console.WriteLine(msg);
    Environment.Exit(1);
}

void EmitWord(int x)
{
    for (int i = 0; i < 4; i++) code.Add((byte)((x >> (8 * i)) & 0xff));
}

void EmitWordAt(int at, int n)
{
    for (int i = 0; i < 4; i++) code[at + i] = (byte)((n >> (8 * i)) & 0xff);
}

int BytesToInt(int at)
{
    int v = 0;
    for (int i = 0; i < 4; i++) v |= code[at + i] << (8 * i);
    return v;
}

int Hole()
{
    int t = code.Count;
    EmitWord(0);
    return t;
}

int FetchVarOffset(string name)
{
    int n = globals.IndexOf(name);
    if (n < 0) { globals.Add(name); n = globals.Count - 1; }
    return n;
}

int FetchStringOffset(string s)
{
    int n = stringPool.IndexOf(s);
    if (n < 0) { stringPool.Add(s); n = stringPool.Count - 1; }
    return n;
}

void CodeGen(Node? x)
{
    if (x == null) return;
    switch (x.Type)
    {
        case "Ident":
            code.Add(FETCH);
            EmitWord(FetchVarOffset(x.Value));
            break;
        case "Integer":
            code.Add(PUSH);
            EmitWord(int.Parse(x.Value));
            break;
        case "String":
            code.Add(PUSH);
            EmitWord(FetchStringOffset(x.Value));
            break;
        case "Assign":
        {
            int n = FetchVarOffset(x.Left!.Value);
            CodeGen(x.Right);
            code.Add(STORE);
            EmitWord(n);
            break;
        }
        case "If":
        {
            CodeGen(x.Left);                  // expr
            code.Add(JZ);                     // if false, jump
            int p1 = Hole();                  // make room for jump dest
            CodeGen(x.Right!.Left);           // if true statements
            int p2 = 0;
            if (x.Right.Right != null)
            {
                code.Add(JMP);                // jump over else statements
                p2 = Hole();
            }
            EmitWordAt(p1, code.Count - p1);
            if (x.Right.Right != null)
            {
                CodeGen(x.Right.Right);       // else statements
                EmitWordAt(p2, code.Count - p2);
            }
            break;
        }
        case "While":
        {
            int p1 = code.Count;
            CodeGen(x.Left);
            code.Add(JZ);
            int p2 = Hole();
            CodeGen(x.Right);
            code.Add(JMP);                    // jump back to the top
            EmitWord(p1 - code.Count);
            EmitWordAt(p2, code.Count - p2);
            break;
        }
        case "Sequence":
            CodeGen(x.Left);
            CodeGen(x.Right);
            break;
        case "Prtc":
            CodeGen(x.Left);
            code.Add(PRTC);
            break;
        case "Prti":
            CodeGen(x.Left);
            code.Add(PRTI);
            break;
        case "Prts":
            CodeGen(x.Left);
            code.Add(PRTS);
            break;
        default:
            if (operators.TryGetValue(x.Type, out int op))
            {
                CodeGen(x.Left);
                CodeGen(x.Right);
                code.Add((byte)op);
            }
            else if (unaryOperators.TryGetValue(x.Type, out int uop))
            {
                CodeGen(x.Left);
                code.Add((byte)uop);
            }
            else Fail("error in code generator - found " + x.Type + ", expecting operator");
            break;
    }
}

void ListCode()
{
    var sb = new StringBuilder();
    sb.Append("Datasize: " + globals.Count + " Strings: " + stringPool.Count + "\n");
    foreach (var s in stringPool) sb.Append(s + "\n");
    int pc = 0;
    while (pc < code.Count)
    {
        sb.Append(pc.ToString().PadLeft(4) + " ");
        int op = code[pc++];
        if (op == FETCH || op == STORE) { sb.Append(opNames[op] + " [" + BytesToInt(pc) + "]\n"); pc += 4; }
        else if (op == PUSH) { sb.Append("push  " + BytesToInt(pc) + "\n"); pc += 4; }
        else if (op == JMP) { sb.Append("jmp    (" + BytesToInt(pc) + ") " + (pc + BytesToInt(pc)) + "\n"); pc += 4; }
        else if (op == JZ) { sb.Append("jz     (" + BytesToInt(pc) + ") " + (pc + BytesToInt(pc)) + "\n"); pc += 4; }
        else if (op >= ADD && op <= HALT) sb.Append(opNames[op] + "\n");
        else Fail("list_code: Unknown opcode " + op);
    }
    Console.Out.Write(sb.ToString());
}

Node? LoadAst()
{
    var line = inputPos < inputLines.Length ? inputLines[inputPos++].TrimEnd() : "";
    int sp = line.IndexOf(' ');
    var text = sp < 0 ? line : line.Substring(0, sp);
    if (text == ";") return null;
    if (!allSyms.TryGetValue(text, out var type)) { Fail("Unknown token " + text); return null; }
    if (sp >= 0) return new Node { Type = type, Value = line.Substring(sp).TrimStart() };
    var left = LoadAst();
    var right = LoadAst();
    return new Node { Type = type, Left = left, Right = right };
}

class Node
{
    public string Type = "";
    public Node? Left, Right;
    public string Value = "";
}
