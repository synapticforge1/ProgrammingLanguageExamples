// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#define TRACE_ON
#define VERBOSE
#undef VERBOSE
#nullable enable
using System;
using System.Runtime.CompilerServices;

#if TRACE_ON
Console.WriteLine("#define TRACE_ON: this line is compiled");
#endif
#if VERBOSE
Console.WriteLine("VERBOSE is defined");
#else
Console.WriteLine("#undef VERBOSE: VERBOSE is not defined");
#endif

#pragma warning disable CS0219
int unusedValue = 1; // CS0219 (assigned but never used) is silenced by the pragma
#pragma warning restore CS0219
Console.WriteLine("#pragma warning disable/restore CS0219 around an unused variable");

#pragma warning disable CS0618
Console.WriteLine("[Obsolete] OldAdd(2, 3) = " + Helper.OldAdd(2, 3));
#pragma warning restore CS0618

Console.WriteLine("[MethodImpl(NoInlining)] Add(2, 3) = " + Helper.Add(2, 3));

string? maybe = null; // #nullable enable allows the ? annotation
Console.WriteLine("#nullable enable: maybe is " + (maybe ?? "null"));

static class Helper
{
    [Obsolete("use Add")]
    public static int OldAdd(int a, int b) => a + b;

    [MethodImpl(MethodImplOptions.NoInlining)]
    public static int Add(int a, int b) => a + b;
}
