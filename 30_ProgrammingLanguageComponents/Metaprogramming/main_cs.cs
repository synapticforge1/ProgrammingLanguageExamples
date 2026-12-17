// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_kt.kt (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C# has no macros; a file-based app cannot run source generators. The program builds code as data with expression
// trees (the lambda is assembled from nodes, compiled and called) and reads a custom attribute with reflection.
using System;
using System.Linq;
using System.Linq.Expressions;
using System.Reflection;

// x => x * (1 + 2) + 10, assembled from nodes
var x = Expression.Parameter(typeof(int), "x");
var body = Expression.Add(Expression.Multiply(x, Expression.Add(Expression.Constant(1), Expression.Constant(2))), Expression.Constant(10));
var lambda = Expression.Lambda<Func<int, int>>(body, x);
Console.WriteLine(lambda);
Console.WriteLine(lambda.Compile()(5));

foreach (var m in typeof(Tools).GetMethods(BindingFlags.Public | BindingFlags.Static).OrderBy(m => m.Name))
{
    var a = m.GetCustomAttribute<CommandAttribute>();
    if (a != null) Console.WriteLine($"{a.Name}(7) -> {m.Invoke(null, new object[] { 7 })}");
}

[AttributeUsage(AttributeTargets.Method)]
class CommandAttribute : Attribute { public string Name; public CommandAttribute(string n) { Name = n; } }

static class Tools
{
    [Command("double")] public static int Twice(int x) => 2 * x;
    [Command("square")] public static int Sq(int x) => x * x;
    public static int Other(int x) => -x;
}
