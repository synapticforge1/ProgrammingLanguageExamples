// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Runtime.InteropServices;

string[] grid = {
    "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
    "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"
};
foreach (var line in grid)
    Console.WriteLine(line);

char c = grid[5][2]; // the program's own copy (D65 fallback)

// On a real console, read the character back from the screen instead.
if (!Console.IsOutputRedirected)
{
    IntPtr conout = Native.GetStdHandle(-11); // STD_OUTPUT_HANDLE
    if (Native.GetConsoleScreenBufferInfo(conout, out var info))
    {
        var pos = new Native.Coord { X = 2, Y = (short)(info.CursorPosition.Y - 10 + 5) }; // column 3, row 6 of the grid
        var buf = new char[1];
        if (Native.ReadConsoleOutputCharacterW(conout, buf, 1, pos, out uint len) && len > 0)
            c = buf[0];
    }
}

Console.WriteLine("Character at column 3, row 6 = " + c);

static class Native
{
    [StructLayout(LayoutKind.Sequential)]
    public struct Coord { public short X; public short Y; }
    [StructLayout(LayoutKind.Sequential)]
    public struct SmallRect { public short Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)]
    public struct ConsoleScreenBufferInfo
    {
        public Coord Size;
        public Coord CursorPosition;
        public ushort Attributes;
        public SmallRect Window;
        public Coord MaximumWindowSize;
    }

    [DllImport("kernel32.dll")]
    public static extern IntPtr GetStdHandle(int n);
    [DllImport("kernel32.dll")]
    public static extern bool GetConsoleScreenBufferInfo(IntPtr h, out ConsoleScreenBufferInfo info);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    public static extern bool ReadConsoleOutputCharacterW(IntPtr h, [Out] char[] buf, uint len, Coord pos, out uint read);
}
