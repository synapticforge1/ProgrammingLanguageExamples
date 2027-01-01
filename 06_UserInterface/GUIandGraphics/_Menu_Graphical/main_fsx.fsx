// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
open System
open System.IO
open System.Reflection
open System.Runtime.InteropServices

type Callback = delegate of nativeint * nativeint * nativeint -> unit

[<DllImport("webview")>]
extern nativeint webview_create(int debug, nativeint parent)
[<DllImport("webview")>]
extern int webview_destroy(nativeint window)
[<DllImport("webview")>]
extern int webview_run(nativeint window)
[<DllImport("webview")>]
extern int webview_terminate(nativeint window)
[<DllImport("webview")>]
extern int webview_set_title(nativeint window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string title)
[<DllImport("webview")>]
extern int webview_set_size(nativeint window, int width, int height, int hint)
[<DllImport("webview")>]
extern int webview_bind(nativeint window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string name, Callback f, nativeint argument)
[<DllImport("webview")>]
extern int webview_init(nativeint window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string script)
[<DllImport("webview")>]
extern int webview_set_html(nativeint window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string html)

// verify.ts gives the path of the library it built; otherwise .NET looks for it by name.
let load (name: string) =
    let path = match Environment.GetEnvironmentVariable "EXAMPLE_LIBRARY" with null -> name | p -> p
    match NativeLibrary.TryLoad path with
    | true, library -> library
    | _ -> 0n
NativeLibrary.SetDllImportResolver(Assembly.GetExecutingAssembly(), DllImportResolver(fun name _ _ -> load name))

// The page's arguments arrive as a JSON list, here ["..."].
let first (arguments: nativeint) =
    let text = Marshal.PtrToStringUTF8 arguments
    text.Substring(2, text.Length - 4)
let printLine = Callback(fun _ arguments _ -> printfn "%s" (first arguments))
let submit = Callback(fun _ arguments window ->
    printfn "You chose : %s" (first arguments)
    webview_terminate window |> ignore)

let html = File.ReadAllText "rsc/index.html"
let window = webview_create (0, 0n)
if window = 0n then
    printfn "Window not created"
    exit 1
webview_set_title (window, "M E N U") |> ignore
webview_set_size (window, 500, 450, 0) |> ignore
webview_bind (window, "printLine", printLine, window) |> ignore
webview_bind (window, "uiSubmit", submit, window) |> ignore
webview_init (window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });") |> ignore
webview_set_html (window, html) |> ignore
printfn "Window created: M E N U"
webview_run window |> ignore // until submit ends it
webview_destroy window |> ignore
GC.KeepAlive printLine // the library held only pointers to them
GC.KeepAlive submit
printfn "Window closed"
