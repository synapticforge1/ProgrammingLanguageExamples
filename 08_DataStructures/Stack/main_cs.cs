// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Generic Stack
System.Collections.Generic.Stack<int> stack = new System.Collections.Generic.Stack<int>();
bool isEmpty() => stack.Count == 0;
System.Console.WriteLine("empty: " + (isEmpty() ? "true" : "false"));
for (int i = 1; i <= 3; i++)
{
    stack.Push(i);
    System.Console.WriteLine("push " + i);
}
System.Console.WriteLine("empty: " + (isEmpty() ? "true" : "false"));
while (!isEmpty())
{
    int top = stack.Peek(); // Peek without Popping.
    top = stack.Pop();
    System.Console.WriteLine("pop " + top);
}
System.Console.WriteLine("empty: " + (isEmpty() ? "true" : "false"));
