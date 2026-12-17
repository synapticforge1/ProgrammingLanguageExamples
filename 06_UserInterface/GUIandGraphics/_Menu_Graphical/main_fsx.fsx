// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through P/Invoke; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Runtime.InteropServices
open System.Text

[<Struct; StructLayout(LayoutKind.Sequential)>]
type MSG =
    val mutable hwnd: nativeint
    val mutable message: uint32
    val mutable wParam: unativeint
    val mutable lParam: nativeint
    val mutable time: uint32
    val mutable x: int
    val mutable y: int

module Win =
    [<DllImport("user32", CharSet = CharSet.Unicode)>]
    extern nativeint CreateWindowExW(uint32 ex, string cls, string name, uint32 style, int x, int y, int w, int h, nativeint parent, nativeint menu, nativeint inst, nativeint param)
    [<DllImport("user32")>]
    extern nativeint CreateMenu()
    [<DllImport("user32")>]
    extern nativeint CreatePopupMenu()
    [<DllImport("user32", CharSet = CharSet.Unicode)>]
    extern bool AppendMenuW(nativeint menu, uint32 flags, unativeint id, string text)
    [<DllImport("user32")>]
    extern bool SetMenu(nativeint hwnd, nativeint menu)
    [<DllImport("user32")>]
    extern int GetMenuItemCount(nativeint menu)
    [<DllImport("user32", CharSet = CharSet.Unicode)>]
    extern int GetMenuStringW(nativeint menu, uint32 id, StringBuilder text, int max, uint32 flags)
    [<DllImport("user32")>]
    extern bool ShowWindow(nativeint hwnd, int cmd)
    [<DllImport("user32")>]
    extern bool PostMessageW(nativeint hwnd, uint32 msg, unativeint w, nativeint l)
    [<DllImport("user32")>]
    extern bool PeekMessageW(MSG& msg, nativeint hwnd, uint32 min, uint32 max, uint32 remove)
    [<DllImport("user32")>]
    extern bool DestroyWindow(nativeint hwnd)
    [<DllImport("user32")>]
    extern bool IsWindow(nativeint hwnd)
    [<DllImport("kernel32")>]
    extern void Sleep(uint32 ms)

Console.OutputEncoding <- UTF8Encoding(false)
let menuString (popup: nativeint) (id: uint32) =
    let sb = StringBuilder(64)
    Win.GetMenuStringW(popup, id, sb, 64, 0u) |> ignore
    sb.ToString()

let labels = [| "1: fee fie"; "2: huff and puff"; "3: mirror mirror"; "4: tick tock"; "5: Exit" |]
let hwnd = Win.CreateWindowExW(0u, "STATIC", "M E N U", 0x10CF0000u, 100, 100, 500, 450, 0n, 0n, 0n, 0n)
let bar = Win.CreateMenu()
let popup = Win.CreatePopupMenu()
for i in 0 .. 4 do Win.AppendMenuW(popup, 0u, unativeint (i + 1), labels.[i]) |> ignore
Win.AppendMenuW(bar, 0x10u, unativeint popup, "M E N U") |> ignore
Win.SetMenu(hwnd, bar) |> ignore
Win.ShowWindow(hwnd, 5) |> ignore
printfn "Window created: M E N U"

printfn "Menu items: %d" (Win.GetMenuItemCount popup)
for i in 1u .. 5u do printfn "%s" (menuString popup i)

// choose item 3 as the user would: the menu sends WM_COMMAND with the item id
Win.PostMessageW(hwnd, 0x0111u, 3un, 0n) |> ignore
let mutable msg = MSG()
let mutable found = false
while not found do
    if Win.PeekMessageW(&msg, 0n, 0u, 0u, 1u) && msg.message = 0x0111u then found <- true
let text = menuString popup (uint32 msg.wParam)
printfn "Menu item invoked: %d" (uint32 msg.wParam)
printfn "You chose : %s" (text.Substring 3)

Win.Sleep 1000u
Win.DestroyWindow hwnd |> ignore
printfn "%s" (if Win.IsWindow hwnd then "Window open" else "Window closed")
