// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stack (decimal, as in the solution) is printed as main_py does: a list of floats in Python's repr;
// every value here is exact in decimal, and ".0" is added to whole numbers.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Threading;

Thread.CurrentThread.CurrentCulture = CultureInfo.InvariantCulture;

string rpn = "3 4 2 * 1 5 - 2 3 ^ ^ / +";
CalculateRPN(rpn);

static decimal CalculateRPN(string rpn)
{
    string[] rpnTokens = rpn.Split(' ');
    Stack<decimal> stack = new Stack<decimal>();
    decimal number = decimal.Zero;

    foreach (string token in rpnTokens)
    {
        if (decimal.TryParse(token, out number))
        {
            stack.Push(number);
        }
        else
        {
            switch (token)
            {
                case "^":
                case "pow":
                    {
                        number = stack.Pop();
                        stack.Push((decimal)Math.Pow((double)stack.Pop(), (double)number));
                        break;
                    }
                case "ln":
                    {
                        stack.Push((decimal)Math.Log((double)stack.Pop(), Math.E));
                        break;
                    }
                case "sqrt":
                    {
                        stack.Push((decimal)Math.Sqrt((double)stack.Pop()));
                        break;
                    }
                case "*":
                    {
                        stack.Push(stack.Pop() * stack.Pop());
                        break;
                    }
                case "/":
                    {
                        number = stack.Pop();
                        stack.Push(stack.Pop() / number);
                        break;
                    }
                case "+":
                    {
                        stack.Push(stack.Pop() + stack.Pop());
                        break;
                    }
                case "-":
                    {
                        number = stack.Pop();
                        stack.Push(stack.Pop() - number);
                        break;
                    }
                default:
                    Console.WriteLine("Error in CalculateRPN(string) Method!");
                    break;
            }
        }
        PrintState(token, stack);
    }

    return stack.Pop();
}

static void PrintState(string token, Stack<decimal> stack)
{
    decimal[] arr = stack.ToArray();
    Console.WriteLine(token + " [" + string.Join(", ", arr.Reverse().Select(Repr)) + "]");
}

static string Repr(decimal d)
{
    string s = d.ToString(CultureInfo.InvariantCulture);
    return s.Contains('.') ? s : s + ".0";
}
