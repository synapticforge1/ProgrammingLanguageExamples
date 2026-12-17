// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_cs.cs (Rosetta Code has no F# solution; D67: the Win32 API through P/Invoke, because fsi has no Windows Forms reference). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Diagnostics
open System.Runtime.InteropServices
open System.Text
open System.Threading

module Native =
    [<DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)>]
    extern IntPtr CreateWindowExW(uint32 ex, string cls, string name, uint32 style, int x, int y, int w, int h,
                                  IntPtr parent, IntPtr menu, IntPtr inst, IntPtr param)

    [<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
    extern int GetWindowTextW(IntPtr win, StringBuilder buf, int n)

    [<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
    extern bool PeekMessageW(byte[] msg, IntPtr win, uint32 lo, uint32 hi, uint32 remove)

    [<DllImport("user32.dll")>]
    extern bool TranslateMessage(byte[] msg)

    [<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
    extern IntPtr DispatchMessageW(byte[] msg)

    [<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
    extern IntPtr SendMessageW(IntPtr win, uint32 msg, IntPtr wParam, IntPtr lParam)

    [<DllImport("user32.dll")>]
    extern bool IsWindow(IntPtr win)

// STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
let win = Native.CreateWindowExW(0u, "STATIC", "Hello", 0x10CF0000u, 100, 100, 400, 300, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero)
if win = IntPtr.Zero then
    printfn "Window not created"
else
    let title = StringBuilder(64)
    Native.GetWindowTextW(win, title, 64) |> ignore
    printfn "Window created: %s" (title.ToString())

    // keep the window open for about a second, handling its messages
    let msg : byte[] = Array.zeroCreate 48
    let sw = Stopwatch.StartNew()
    while sw.ElapsedMilliseconds < 1000L do
        while Native.PeekMessageW(msg, IntPtr.Zero, 0u, 0u, 1u) do
            Native.TranslateMessage(msg) |> ignore
            Native.DispatchMessageW(msg) |> ignore
        Thread.Sleep 10

    Native.SendMessageW(win, 0x0010u, IntPtr.Zero, IntPtr.Zero) |> ignore   // WM_CLOSE: the request to close
    printfn "%s" (if Native.IsWindow win then "Window still open" else "Window closed")
