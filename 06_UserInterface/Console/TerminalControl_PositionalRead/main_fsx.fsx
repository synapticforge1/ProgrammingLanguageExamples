// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Runtime.InteropServices

[<Struct; StructLayout(LayoutKind.Sequential)>]
type Coord =
    val mutable X: int16
    val mutable Y: int16

[<Struct; StructLayout(LayoutKind.Sequential)>]
type SmallRect =
    val mutable Left: int16
    val mutable Top: int16
    val mutable Right: int16
    val mutable Bottom: int16

[<Struct; StructLayout(LayoutKind.Sequential)>]
type ConsoleScreenBufferInfo =
    val mutable Size: Coord
    val mutable CursorPosition: Coord
    val mutable Attributes: uint16
    val mutable Window: SmallRect
    val mutable MaximumWindowSize: Coord

[<DllImport("kernel32.dll")>]
extern nativeint GetStdHandle(int n)

[<DllImport("kernel32.dll")>]
extern bool GetConsoleScreenBufferInfo(nativeint h, ConsoleScreenBufferInfo& info)

[<DllImport("kernel32.dll", CharSet = CharSet.Unicode)>]
extern bool ReadConsoleOutputCharacterW(nativeint h, char[] buf, uint32 len, Coord pos, uint32& read)

let grid =
    [| "T@4;4G,XIJ"; ">C+PE0)RM;"; "JEV6B/8E?H"; "FSC>41UIGR"; "V>41JMXMOW"
       "IY0*KH6M;B"; "-6<UL*>DU7"; "MZ))<5D:B8"; ".@UB/P6UQ)"; "<9HYH)<ZJF" |]
for line in grid do
    Console.WriteLine line

let mutable c = grid.[5].[2] // the program's own copy (D65 fallback)

// On a real console, read the character back from the screen instead.
if not Console.IsOutputRedirected then
    let conout = GetStdHandle(-11) // STD_OUTPUT_HANDLE
    let mutable info = ConsoleScreenBufferInfo()
    if GetConsoleScreenBufferInfo(conout, &info) then
        let mutable pos = Coord()
        pos.X <- 2s // column 3
        pos.Y <- info.CursorPosition.Y - 10s + 5s // row 6 of the grid
        let buf = Array.zeroCreate<char> 1
        let mutable len = 0u
        if ReadConsoleOutputCharacterW(conout, buf, 1u, pos, &len) && len > 0u then
            c <- buf.[0]

printfn "Character at column 3, row 6 = %c" c
