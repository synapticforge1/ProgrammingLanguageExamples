// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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
let closeWindow = Callback(fun _ arguments window ->
    let text = Marshal.PtrToStringUTF8 arguments
    printfn "The page shows: %s" (text.Substring(2, text.Length - 4))
    webview_terminate window |> ignore)

let html = File.ReadAllText "rsc/index.html"
let window = webview_create (0, 0n)
if window = 0n then
    printfn "Window not created"
    exit 1
webview_set_title (window, "Hello") |> ignore
webview_set_size (window, 800, 600, 0) |> ignore
webview_bind (window, "closeWindow", closeWindow, window) |> ignore
webview_init (window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));") |> ignore
webview_set_html (window, html) |> ignore
printfn "Window created: Hello"
webview_run window |> ignore // until closeWindow ends it
webview_destroy window |> ignore
GC.KeepAlive closeWindow // the library held only a pointer to it
printfn "Window closed"
