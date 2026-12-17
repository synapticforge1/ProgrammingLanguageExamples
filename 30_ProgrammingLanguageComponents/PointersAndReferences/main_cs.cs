// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_java.java (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Linq;

static void Foo(string s) => Console.WriteLine(s);

var d = new Cell { Value = 10 };
Console.WriteLine(d.Value);

Action<string>[] b = { Foo }; // a delegate in an array
b[0]("foo");

var variable = new Cell { Value = 3 };
var pointer = variable; // another reference to the same object
Console.WriteLine($"var = {variable.Value}, *pointer = {pointer.Value}");
pointer.Value = 42;
Console.WriteLine($"after *pointer = 42: var = {variable.Value}");
var other = new Cell { Value = 7 };
pointer = other;
Console.WriteLine($"pointer rebound to other: *pointer = {pointer.Value}");

int[] array = { 1, 2, 3, 7 };
int offset = 3; // safe C# has no pointer arithmetic: an index plays the offset
Console.WriteLine($"element 4 through an array pointer: {array[offset]}");

var x = new Cell { Value = 0 };
var alias = x;
x.Value = 5;
Console.WriteLine($"alias of an object sees the change: {alias.Value}");

int[] arr = { 1, 2, 3 };
int[] same = arr;
arr[0] = 99;
int[] copy = (int[])arr.Clone();
arr[1] = 77;
Console.WriteLine($"arr = {string.Join(" ", arr)}, alias = {string.Join(" ", same)}, copy = {string.Join(" ", copy)}");

pointer = null;
Console.WriteLine($"pointer is null: {(pointer == null ? "true" : "false")}");

class Cell { public int Value; }
