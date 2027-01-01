// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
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
[<DllImport("webview")>]
extern nativeint webview_get_window(nativeint window)
[<DllImport("webview")>]
extern int webview_eval(nativeint window, [<MarshalAs(UnmanagedType.LPUTF8Str)>] string script)
// These functions are in window.cc, which verify.ts builds into the library.
[<DllImport("webview")>]
extern int window_visible(nativeint handle)
[<DllImport("webview")>]
extern int window_minimized(nativeint handle)
[<DllImport("webview")>]
extern int window_maximized(nativeint handle)
[<DllImport("webview")>]
extern int window_x(nativeint handle)
[<DllImport("webview")>]
extern int window_y(nativeint handle)
[<DllImport("webview")>]
extern int window_width(nativeint handle)
[<DllImport("webview")>]
extern int window_height(nativeint handle)
[<DllImport("webview")>]
extern int window_exists(nativeint handle)
[<DllImport("webview")>]
extern void window_hide(nativeint handle)
[<DllImport("webview")>]
extern void window_show(nativeint handle)
[<DllImport("webview")>]
extern void window_minimize(nativeint handle)
[<DllImport("webview")>]
extern void window_maximize(nativeint handle)
[<DllImport("webview")>]
extern void window_restore(nativeint handle)
[<DllImport("webview")>]
extern void window_move(nativeint handle, int x, int y)
[<DllImport("webview")>]
extern void window_resize(nativeint handle, int width, int height)

// verify.ts gives the path of the library it built; otherwise .NET looks for it by name.
let load (name: string) =
    let path = match Environment.GetEnvironmentVariable "EXAMPLE_LIBRARY" with null -> name | p -> p
    match NativeLibrary.TryLoad path with
    | true, library -> library
    | _ -> 0n
NativeLibrary.SetDllImportResolver(Assembly.GetExecutingAssembly(), DllImportResolver(fun name _ _ -> load name))

let yes value = if value <> 0 then "true" else "false"

// Does each thing once and prints what the system then reports.
let runSteps = Callback(fun _ _ window ->
    let handle = webview_get_window window
    window_hide handle
    printfn "Window hidden: visible=%s" (yes (window_visible handle))
    window_show handle
    printfn "Window shown: visible=%s" (yes (window_visible handle))
    window_minimize handle
    printfn "Window minimized: minimized=%s" (yes (window_minimized handle))
    window_restore handle
    printfn "Window restored: minimized=%s maximized=%s" (yes (window_minimized handle)) (yes (window_maximized handle))
    window_maximize handle
    printfn "Window maximized: maximized=%s" (yes (window_maximized handle))
    window_restore handle
    printfn "Window restored: minimized=%s maximized=%s" (yes (window_minimized handle)) (yes (window_maximized handle))
    window_move (handle, 100, 80)
    printfn "Window moved: x=%d y=%d" (window_x handle) (window_y handle)
    window_resize (handle, 640, 480)
    printfn "Window resized: width=%d height=%d" (window_width handle) (window_height handle)
    webview_eval (window, "setTimeout(uiTerminate, 1000)") |> ignore)

// The three buttons of the page.
let maximize = Callback(fun _ _ window ->
    let handle = webview_get_window window
    if window_maximized handle <> 0 then window_restore handle else window_maximize handle)
let minimize = Callback(fun _ _ window -> window_minimize (webview_get_window window))
let terminate = Callback(fun _ _ window -> webview_terminate window |> ignore)

let html = File.ReadAllText "rsc/index.html"
let window = webview_create (0, 0n)
if window = 0n then
    printfn "Window not created"
    exit 1
webview_set_title (window, "Universal Window Manager") |> ignore
webview_set_size (window, 800, 600, 0) |> ignore
webview_bind (window, "runSteps", runSteps, window) |> ignore
webview_bind (window, "uiMaximize", maximize, window) |> ignore
webview_bind (window, "uiMinimize", minimize, window) |> ignore
webview_bind (window, "uiTerminate", terminate, window) |> ignore
webview_init (window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));") |> ignore
webview_set_html (window, html) |> ignore
printfn "Window created: Universal Window Manager"
let handle = webview_get_window window
webview_run window |> ignore // until terminate ends it
webview_destroy window |> ignore
for callback in [ runSteps; maximize; minimize; terminate ] do
    GC.KeepAlive callback // the library held only pointers to them
printfn "Window closed: exists=%s" (yes (window_exists handle))
