// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

var name = args.Length > 0 ? args[0] : "rsc/input.txt";
if (!File.Exists(name))
{
    Vm.Error("Can't open " + name);
}
var dataSize = Vm.LoadCode(File.ReadAllText(name));
Vm.Run(dataSize);
var stdout = Console.OpenStandardOutput();
var bytes = new UTF8Encoding(false).GetBytes(Vm.Out.ToString());
stdout.Write(bytes, 0, bytes.Length);
stdout.Flush();

static class Vm
{
    const int FETCH = 0, STORE = 1, PUSH = 2, ADD = 3, SUB = 4, MUL = 5, DIV = 6, MOD = 7, LT = 8, GT = 9,
        LE = 10, GE = 11, EQ = 12, NE = 13, AND = 14, OR = 15, NEG = 16, NOT = 17, JMP = 18, JZ = 19,
        PRTC = 20, PRTS = 21, PRTI = 22, HALT = 23;

    static readonly Dictionary<string, int> CodeMap = new()
    {
        ["fetch"] = FETCH, ["store"] = STORE, ["push"] = PUSH, ["add"] = ADD, ["sub"] = SUB, ["mul"] = MUL,
        ["div"] = DIV, ["mod"] = MOD, ["lt"] = LT, ["gt"] = GT, ["le"] = LE, ["ge"] = GE, ["eq"] = EQ,
        ["ne"] = NE, ["and"] = AND, ["or"] = OR, ["not"] = NOT, ["neg"] = NEG, ["jmp"] = JMP, ["jz"] = JZ,
        ["prtc"] = PRTC, ["prts"] = PRTS, ["prti"] = PRTI, ["halt"] = HALT,
    };

    static readonly List<byte> Code = new();
    static readonly List<string> StringPool = new();
    const int WordSize = 4;
    public static readonly StringBuilder Out = new();

    public static void Error(string msg)
    {
        Console.WriteLine(msg);
        Environment.Exit(1);
    }

    static void EmitWord(int x)
    {
        foreach (var b in BitConverter.GetBytes(x)) Code.Add(b);
    }

    static int BytesToInt(int pc) => BitConverter.ToInt32(Code.GetRange(pc, 4).ToArray(), 0);

    public static void Run(int dataSize)
    {
        var stack = new List<int>();
        for (int i = 0; i < dataSize + 1; i++) stack.Add(0);
        int pc = 0;
        while (true)
        {
            int op = Code[pc];
            pc += 1;
            int n = stack.Count;
            switch (op)
            {
                case FETCH: stack.Add(stack[BytesToInt(pc)]); pc += WordSize; break;
                case STORE: { int v = Pop(stack); stack[BytesToInt(pc)] = v; pc += WordSize; break; }
                case PUSH: stack.Add(BytesToInt(pc)); pc += WordSize; break;
                case ADD: stack[n - 2] = unchecked(stack[n - 2] + stack[n - 1]); Pop(stack); break;
                case SUB: stack[n - 2] = unchecked(stack[n - 2] - stack[n - 1]); Pop(stack); break;
                case MUL: stack[n - 2] = unchecked(stack[n - 2] * stack[n - 1]); Pop(stack); break;
                // use C like division semantics
                case DIV: stack[n - 2] = stack[n - 2] / stack[n - 1]; Pop(stack); break;
                case MOD: stack[n - 2] = stack[n - 2] % stack[n - 1]; Pop(stack); break;
                case LT: stack[n - 2] = stack[n - 2] < stack[n - 1] ? 1 : 0; Pop(stack); break;
                case GT: stack[n - 2] = stack[n - 2] > stack[n - 1] ? 1 : 0; Pop(stack); break;
                case LE: stack[n - 2] = stack[n - 2] <= stack[n - 1] ? 1 : 0; Pop(stack); break;
                case GE: stack[n - 2] = stack[n - 2] >= stack[n - 1] ? 1 : 0; Pop(stack); break;
                case EQ: stack[n - 2] = stack[n - 2] == stack[n - 1] ? 1 : 0; Pop(stack); break;
                case NE: stack[n - 2] = stack[n - 2] != stack[n - 1] ? 1 : 0; Pop(stack); break;
                case AND: stack[n - 2] = (stack[n - 2] != 0 && stack[n - 1] != 0) ? 1 : 0; Pop(stack); break;
                case OR: stack[n - 2] = (stack[n - 2] != 0 || stack[n - 1] != 0) ? 1 : 0; Pop(stack); break;
                case NEG: stack[n - 1] = -stack[n - 1]; break;
                case NOT: stack[n - 1] = stack[n - 1] == 0 ? 1 : 0; break;
                case JMP: pc += BytesToInt(pc); break;
                case JZ:
                    if (Pop(stack) != 0) pc += WordSize; else pc += BytesToInt(pc);
                    break;
                case PRTC: Out.Append((char)Pop(stack)); break;
                case PRTS: Out.Append(StringPool[Pop(stack)]); break;
                case PRTI: Out.Append(Pop(stack)); break;
                case HALT: return;
            }
        }
    }

    static int Pop(List<int> s)
    {
        int v = s[s.Count - 1];
        s.RemoveAt(s.Count - 1);
        return v;
    }

    static string StrTrans(string srce)
    {
        var dest = new StringBuilder();
        int i = 0;
        while (i < srce.Length)
        {
            if (srce[i] == '\\' && i + 1 < srce.Length)
            {
                if (srce[i + 1] == 'n') { dest.Append('\n'); i += 2; }
                else if (srce[i + 1] == '\\') { dest.Append('\\'); i += 2; }
                else { dest.Append(srce[i]); i += 1; }
            }
            else
            {
                dest.Append(srce[i]);
                i += 1;
            }
        }
        return dest.ToString();
    }

    public static int LoadCode(string text)
    {
        var lines = text.Split('\n');
        int ln = 0;
        var first = lines[ln++];
        if (first.Length == 0) Error("empty line");
        var lineList = first.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
        int dataSize = int.Parse(lineList[1]);
        int nStrings = int.Parse(lineList[3]);

        for (int i = 0; i < nStrings; i++)
        {
            StringPool.Add(StrTrans(lines[ln++].Trim().Trim('"')));
        }

        for (; ln < lines.Length; ln++)
        {
            var parts = lines[ln].Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
            if (parts.Length == 0) continue;
            int offset = int.Parse(parts[0]);
            string instr = parts[1];
            if (!CodeMap.TryGetValue(instr, out int opcode))
            {
                Error($"Unknown instruction {instr} at {offset}");
            }
            Code.Add((byte)opcode);
            if (opcode == JMP || opcode == JZ)
            {
                int p = int.Parse(parts[3]);
                EmitWord(p - (offset + 1));
            }
            else if (opcode == PUSH)
            {
                EmitWord(int.Parse(parts[2]));
            }
            else if (opcode == FETCH || opcode == STORE)
            {
                EmitWord(int.Parse(parts[2].Trim('[', ']')));
            }
        }
        return dataSize;
    }
}
