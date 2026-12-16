// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no C# solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Globalization;

const string expr = "(1+3)*7";
var astTree = Yacc.Lex(expr, new Yaccer());
Console.WriteLine($"{expr} = {Yacc.Fmt(astTree.Eval())}");

class Node
{
    public char Op; // 'n' for a number leaf
    public double Value;
    public Node? Left, Right;

    public double Eval()
    {
        if (Op == 'n') return Value;
        double a = Left!.Eval(), b = Right!.Eval();
        switch (Op)
        {
            case '+': return a + b;
            case '-': return a - b;
            case '*': return a * b;
            default: return a / b;
        }
    }
}

class Yaccer
{
    List<char> operstak = new();
    List<Node> nodestak = new();
    bool expectValue = true; // state1 (a value or open paren) versus state2 (an operator or close paren)

    // precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
    static int StackPrec(char op) => op == '(' ? 0 : (op == '+' || op == '-') ? 2 : 3;
    // precedence an arriving operator reduces against (index 2 of main_py's tuple)
    static int ArrivePrec(char op) => op == '(' ? 8 : (op == '+' || op == '-') ? 2 : 3;

    public void V(string valStrg)
    {
        if (!expectValue) { SyntaxErr(valStrg); return; }
        nodestak.Add(new Node { Op = 'n', Value = double.Parse(valStrg, CultureInfo.InvariantCulture) });
        expectValue = false;
    }

    public void O(char operchar)
    {
        if (expectValue) { SyntaxErr(operchar.ToString()); return; }
        Redeuce(ArrivePrec(operchar));
        operstak.Add(operchar);
        expectValue = true;
    }

    public void Po(char operchar)
    {
        if (!expectValue) { SyntaxErr(operchar.ToString()); return; }
        Redeuce(ArrivePrec(operchar));
        operstak.Add(operchar);
        expectValue = true;
    }

    void SyntaxErr(string c)
    {
        Console.WriteLine($"parse error - near operator \"{c}\"");
    }

    public void Pc(char operchar)
    {
        if (expectValue) { SyntaxErr(operchar.ToString()); return; }
        Redeuce(1);
        if (operstak.Count > 0)
            operstak.RemoveAt(operstak.Count - 1); // pop off open parenthesis
        else
            Console.WriteLine("Error - no open parenthesis matches close parens.");
        expectValue = false;
    }

    public Node End()
    {
        Redeuce(0);
        var n = nodestak[^1];
        nodestak.RemoveAt(nodestak.Count - 1);
        return n;
    }

    void Redeuce(int precidence)
    {
        while (operstak.Count > 0)
        {
            char tailOper = operstak[^1];
            if (StackPrec(tailOper) < precidence) break;
            operstak.RemoveAt(operstak.Count - 1);
            var vrgt = nodestak[^1];
            var vlft = nodestak[^2];
            nodestak.RemoveRange(nodestak.Count - 2, 2);
            nodestak.Add(new Node { Op = tailOper, Left = vlft, Right = vrgt });
        }
    }
}

static class Yacc
{
    public static Node Lex(string exprssn, Yaccer p)
    {
        int bgn = -1;
        int cp = -1;
        foreach (char c in exprssn)
        {
            cp += 1;
            if ("+-/*()".IndexOf(c) >= 0)
            {
                if (bgn >= 0) { p.V(exprssn.Substring(bgn, cp - bgn)); bgn = -1; }
                if (c == '(') p.Po(c);
                else if (c == ')') p.Pc(c);
                else p.O(c);
            }
            else if (c == ' ' || c == '\t')
            {
                if (bgn >= 0) { p.V(exprssn.Substring(bgn, cp - bgn)); bgn = -1; }
            }
            else if (c >= '0' && c <= '9')
            {
                if (bgn < 0) bgn = cp;
            }
            else
            {
                Console.WriteLine("Invalid character in expression");
                if (bgn >= 0) { p.V(exprssn.Substring(bgn, cp - bgn)); bgn = -1; }
            }
        }
        if (bgn >= 0) { p.V(exprssn.Substring(bgn, cp + 1 - bgn)); bgn = -1; }
        return p.End();
    }

    public static string Fmt(double x) =>
        x == Math.Floor(x) ? ((long)x).ToString(CultureInfo.InvariantCulture) : x.ToString("R", CultureInfo.InvariantCulture);
}
