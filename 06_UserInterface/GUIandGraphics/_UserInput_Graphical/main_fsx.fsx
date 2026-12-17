// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 controls through P/Invoke (D67; fsi cannot reference Windows Forms without a machine-specific path);
// the program fills the fields itself, reads them back and closes the window after about one second.
open System
open System.Diagnostics
open System.Runtime.InteropServices
open System.Text

[<Struct; StructLayout(LayoutKind.Sequential)>]
type Msg =
    val mutable hwnd: nativeint
    val mutable message: uint32
    val mutable wParam: unativeint
    val mutable lParam: nativeint
    val mutable time: uint32
    val mutable x: int
    val mutable y: int
    val mutable priv: uint32

[<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
extern nativeint CreateWindowExW(uint32 ex, string cls, string text, uint32 style, int x, int y, int w, int h, nativeint parent, nativeint menu, nativeint inst, nativeint param)
[<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
extern bool SetWindowTextW(nativeint h, string text)
[<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
extern int GetWindowTextW(nativeint h, StringBuilder buf, int n)
[<DllImport("user32.dll")>]
extern bool ShowWindow(nativeint h, int cmd)
[<DllImport("user32.dll")>]
extern bool DestroyWindow(nativeint h)
[<DllImport("user32.dll")>]
extern bool PeekMessageW(Msg& m, nativeint h, uint32 lo, uint32 hi, uint32 remove)
[<DllImport("user32.dll")>]
extern bool TranslateMessage(Msg& m)
[<DllImport("user32.dll")>]
extern nativeint DispatchMessageW(Msg& m)
[<DllImport("user32.dll")>]
extern uint32 MsgWaitForMultipleObjects(uint32 n, nativeint handles, bool all, uint32 ms, uint32 mask)

let WS_CHILD = 0x40000000u
let WS_VISIBLE = 0x10000000u
let WS_BORDER = 0x00800000u
let WS_OVERLAPPEDWINDOW = 0x00CF0000u
let ES_AUTOHSCROLL = 0x80u
let ES_NUMBER = 0x2000u

let make style cls text x y w h parent =
    CreateWindowExW(0u, cls, text, style, x, y, w, h, parent, 0n, 0n, 0n)

let readBack h =
    let sb = StringBuilder(256)
    GetWindowTextW(h, sb, 256) |> ignore
    sb.ToString()

let child = WS_CHILD ||| WS_VISIBLE
let win = make (WS_OVERLAPPEDWINDOW ||| WS_VISIBLE) "STATIC" "Insert values" 100 100 360 180 0n
make child "STATIC" "Insert a string" 10 14 110 22 win |> ignore
let entry = make (child ||| WS_BORDER ||| ES_AUTOHSCROLL) "EDIT" "" 130 10 200 24 win
make child "STATIC" "Insert 75000" 10 50 110 22 win |> ignore
let spin = make (child ||| WS_BORDER ||| ES_NUMBER) "EDIT" "" 130 46 200 24 win
make child "BUTTON" "Ok" 130 86 80 28 win |> ignore
printfn "Window created"

// The program fills the controls itself (no human at the keyboard).
SetWindowTextW(entry, "Hello, World") |> ignore
SetWindowTextW(spin, "75000") |> ignore
ShowWindow(win, 5) |> ignore

// Keep the window on screen and serviced for about one second.
let clock = Stopwatch.StartNew()
while clock.ElapsedMilliseconds < 1000L do
    let mutable m = Msg()
    while PeekMessageW(&m, 0n, 0u, 0u, 1u) do
        TranslateMessage(&m) |> ignore
        DispatchMessageW(&m) |> ignore
    MsgWaitForMultipleObjects(0u, 0n, false, 20u, 0x04FFu) |> ignore

// Read the controls back.
printfn "String entered: %s" (readBack entry)
printfn "Integer entered: %d" (int (readBack spin))

DestroyWindow(win) |> ignore
printfn "Window closed"
