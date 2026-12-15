// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
using System;
using System.Text;

static int Query(byte[] data, ref int length)
{
    byte[] message = Encoding.UTF8.GetBytes("Here am I");
    if (length < message.Length) return 0;
    Array.Copy(message, data, message.Length);
    length = message.Length;
    return 1;
}

if (int.TryParse(Console.In.ReadLine()?.Trim(), out int size))
{
    byte[] data = new byte[Math.Max(size, 16)];
    if (Query(data, ref size) != 0)
        Console.Out.Write(Encoding.UTF8.GetString(data, 0, size) + "\n");
}
