// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for .NET 10 (the two Print local functions of the original clash) and the shared output. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    public static void Main() {
        string infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
        Console.WriteLine($"For infix expression: '{infix}'\n");
        string rpn = infix.ToPostfix();
        var table = ShuntingYard.Table;
        int[] widths = Enumerable.Range(0, 5).Select(i => table.Max(r => r[i].Length)).ToArray();
        Console.WriteLine(string.Join(" ", table[0].Select((c, i) => {
            int pad = widths[i] - c.Length;
            return new string(' ', pad / 2) + c + new string(' ', pad - pad / 2);
        })));
        foreach (var r in table.Skip(1))
            Console.WriteLine(string.Join(" ", r.Select((c, i) => c.PadRight(widths[i]))));
        Console.WriteLine($"\n The final output RPN is: '{rpn}'");
    }
}

public static class ShuntingYard
{
    // the steps: token, action, RPN output, operator stack, notes
    public static readonly List<string[]> Table = new() { new[] { "TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES" } };

    private static readonly Dictionary<string, (string symbol, int precedence, bool rightAssociative)> operators
        = new (string symbol, int precedence, bool rightAssociative) [] {
            ("^", 4, true),
            ("*", 3, false),
            ("/", 3, false),
            ("+", 2, false),
            ("-", 2, false)
    }.ToDictionary(op => op.symbol);

    public static string ToPostfix(this string infix) {
        string[] tokens = infix.Split(' ');
        var stack = new Stack<string>();
        var output = new List<string>();
        foreach (string token in tokens) {
            if (int.TryParse(token, out _)) {
                output.Add(token);
                Row(token, "Add number to output", "");
            } else if (operators.TryGetValue(token, out var op1)) {
                string v = token, note = "Pop ops from stack to output";
                while (stack.Count > 0 && operators.TryGetValue(stack.Peek(), out var op2)) {
                    int c = op1.precedence.CompareTo(op2.precedence);
                    if (c < 0 || !op1.rightAssociative && c <= 0) {
                        output.Add(stack.Pop());
                        Row(v, "(Pop op)", note);
                        v = note = "";
                    } else {
                        break;
                    }
                }
                stack.Push(token);
                Row(v, "Push op token to stack", "");
            } else if (token == "(") {
                stack.Push(token);
                Row(token, "Push op token to stack", "");
            } else if (token == ")") {
                string v = token, note = "Pop ops from stack to output";
                string top = "";
                while (stack.Count > 0 && (top = stack.Pop()) != "(") {
                    output.Add(top);
                    Row(v, "(Pop op)", note);
                    v = note = "";
                }
                if (top != "(") throw new ArgumentException("No matching left parenthesis.");
                Row(v, "(Pop & discard \"(\")", note);
                Row(v, "Discard \")\"", "");
            }
        }
        string drain = "Drain stack to output";
        while (stack.Count > 0) {
            var top = stack.Pop();
            if (!operators.ContainsKey(top)) throw new ArgumentException("No matching right parenthesis.");
            output.Add(top);
            Row("", "(Pop op)", drain);
            drain = "";
        }
        return string.Join(" ", output);

        void Row(string v, string action, string note) =>
            Table.Add(new[] { v, action, string.Join(" ", output), string.Join(" ", stack.Reverse()), note });
    }
}
