// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through P/Invoke, on the predefined STATIC window class; D67: the window closes itself after a second.
open System
open System.Runtime.InteropServices
open System.Threading

[<Struct; StructLayout(LayoutKind.Sequential)>]
type Rect =
    val mutable Left: int
    val mutable Top: int
    val mutable Right: int
    val mutable Bottom: int

[<Struct; StructLayout(LayoutKind.Sequential)>]
type Msg =
    val mutable Hwnd: nativeint
    val mutable Message: uint32
    val mutable WParam: unativeint
    val mutable LParam: nativeint
    val mutable Time: uint32
    val mutable PtX: int
    val mutable PtY: int

module Native =
    [<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
    extern nativeint CreateWindowExW(uint32 ex, string cls, string title, uint32 style, int x, int y, int w, int h, nativeint parent, nativeint menu, nativeint inst, nativeint param)
    [<DllImport("user32.dll")>]
    extern bool ShowWindow(nativeint hwnd, int cmd)
    [<DllImport("user32.dll")>]
    extern bool UpdateWindow(nativeint hwnd)
    [<DllImport("user32.dll")>]
    extern bool MoveWindow(nativeint hwnd, int x, int y, int w, int h, bool repaint)
    [<DllImport("user32.dll")>]
    extern bool GetWindowRect(nativeint hwnd, Rect& r)
    [<DllImport("user32.dll")>]
    extern bool IsWindowVisible(nativeint hwnd)
    [<DllImport("user32.dll")>]
    extern bool IsIconic(nativeint hwnd)
    [<DllImport("user32.dll")>]
    extern bool IsZoomed(nativeint hwnd)
    [<DllImport("user32.dll")>]
    extern bool IsWindow(nativeint hwnd)
    [<DllImport("user32.dll")>]
    extern bool DestroyWindow(nativeint hwnd)
    [<DllImport("user32.dll")>]
    extern bool PeekMessageW(Msg& msg, nativeint hwnd, uint32 min, uint32 max, uint32 remove)
    [<DllImport("user32.dll")>]
    extern bool TranslateMessage(Msg& msg)
    [<DllImport("user32.dll")>]
    extern nativeint DispatchMessageW(Msg& msg)

let WS_OVERLAPPEDWINDOW = 0x00CF0000u
let SW_HIDE, SW_MAXIMIZE, SW_SHOW, SW_MINIMIZE, SW_RESTORE = 0, 3, 5, 6, 9

let tf (b: bool) = if b then "true" else "false"

let pump () =
    let mutable msg = Msg()
    while Native.PeekMessageW(&msg, 0n, 0u, 0u, 1u) do
        Native.TranslateMessage(&msg) |> ignore
        Native.DispatchMessageW(&msg) |> ignore

let hwnd = Native.CreateWindowExW(0u, "STATIC", "Universal Window Manager", WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, 0n, 0n, 0n, 0n)
if hwnd = 0n then
    printfn "Window creation failed"
else
    Native.ShowWindow(hwnd, SW_SHOW) |> ignore
    Native.UpdateWindow(hwnd) |> ignore
    pump ()
    printfn "Window created: Universal Window Manager"

    Native.ShowWindow(hwnd, SW_HIDE) |> ignore
    printfn "Window hidden: visible=%s" (tf (Native.IsWindowVisible hwnd))

    Native.ShowWindow(hwnd, SW_SHOW) |> ignore
    printfn "Window shown: visible=%s" (tf (Native.IsWindowVisible hwnd))

    Native.ShowWindow(hwnd, SW_MINIMIZE) |> ignore
    printfn "Window minimized: minimized=%s" (tf (Native.IsIconic hwnd))

    Native.ShowWindow(hwnd, SW_RESTORE) |> ignore
    printfn "Window restored: minimized=%s maximized=%s" (tf (Native.IsIconic hwnd)) (tf (Native.IsZoomed hwnd))

    Native.ShowWindow(hwnd, SW_MAXIMIZE) |> ignore
    printfn "Window maximized: maximized=%s" (tf (Native.IsZoomed hwnd))

    Native.ShowWindow(hwnd, SW_RESTORE) |> ignore
    printfn "Window restored: minimized=%s maximized=%s" (tf (Native.IsIconic hwnd)) (tf (Native.IsZoomed hwnd))

    let mutable r = Rect()
    Native.MoveWindow(hwnd, 100, 80, 400, 300, true) |> ignore
    Native.GetWindowRect(hwnd, &r) |> ignore
    printfn "Window moved: x=%d y=%d" r.Left r.Top

    Native.MoveWindow(hwnd, 100, 80, 640, 480, true) |> ignore
    Native.GetWindowRect(hwnd, &r) |> ignore
    printfn "Window resized: width=%d height=%d" (r.Right - r.Left) (r.Bottom - r.Top)

    pump ()
    Thread.Sleep 1000

    Native.DestroyWindow hwnd |> ignore
    pump ()
    printfn "Window closed: exists=%s" (tf (Native.IsWindow hwnd))
