// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for portability: Marshal.AllocHGlobal instead of kernel32 HeapAlloc. See ATTRIBUTION.md.
using System;
using System.Linq;
using System.Runtime.InteropServices;

// unmanaged heap block, like the RC HeapAlloc
IntPtr p = Marshal.AllocHGlobal(10 * sizeof(int));
int sum = 0;
for (int i = 0; i < 10; i++) { Marshal.WriteInt32(p, i * sizeof(int), i * i); sum += Marshal.ReadInt32(p, i * sizeof(int)); }
Console.WriteLine("heap: 10 ints filled with i*i, sum = " + sum);

p = Marshal.ReAllocHGlobal(p, (IntPtr)(11 * sizeof(int)));
Marshal.WriteInt32(p, 10 * sizeof(int), 100);
sum = 0;
for (int i = 0; i < 11; i++) sum += Marshal.ReadInt32(p, i * sizeof(int));
Console.WriteLine("heap: grown to 11 ints, last = " + Marshal.ReadInt32(p, 10 * sizeof(int)) + ", sum = " + sum);

int[] zeroed = new int[10]; // managed heap, zeroed
Console.WriteLine("heap: zeroed 10 ints, sum = " + zeroed.Sum());

Span<int> onstack = stackalloc int[10]; // stack, discarded when the scope ends
sum = 0;
for (int i = 0; i < 10; i++) { onstack[i] = i * 3; sum += onstack[i]; }
Console.WriteLine("stack: 10 ints filled with i*3, sum = " + sum);

Marshal.FreeHGlobal(p);
Console.WriteLine("released");
