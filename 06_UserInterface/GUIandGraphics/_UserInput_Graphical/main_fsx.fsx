// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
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

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
let submit = Callback(fun _ arguments window ->
    let all = Marshal.PtrToStringUTF8 arguments
    let parts = all.Substring(2, all.Length - 4).Split("\",\"", 2)
    printfn "String entered: %s" parts[1]
    printfn "Integer entered: %d" (int parts[0])
    webview_terminate window |> ignore)

let html = File.ReadAllText "rsc/index.html"
let window = webview_create (0, 0n)
if window = 0n then
    printfn "Window not created"
    exit 1
webview_set_title (window, "Input Example") |> ignore
webview_set_size (window, 400, 300, 0) |> ignore
webview_bind (window, "uiSubmit", submit, window) |> ignore
webview_init (window, "window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });") |> ignore
webview_set_html (window, html) |> ignore
printfn "Window created"
webview_run window |> ignore // until submit ends it
webview_destroy window |> ignore
GC.KeepAlive submit // the library held only a pointer to it
printfn "Window closed"
