// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
using System.Reflection;
using System.Runtime.InteropServices;

// verify.ts gives the path of the library it built; otherwise .NET looks for it by name.
NativeLibrary.SetDllImportResolver(Assembly.GetExecutingAssembly(), (name, _, _) =>
    NativeLibrary.TryLoad(Environment.GetEnvironmentVariable("EXAMPLE_LIBRARY") ?? name, out nint library) ? library : 0);

string html = File.ReadAllText("rsc/index.html");
nint window = Webview.Create(0, 0);
if (window == 0) { Console.WriteLine("Window not created"); return 1; }

static string Yes(int value) => value != 0 ? "true" : "false";

// Does each thing once and prints what the system then reports.
Webview.Callback runSteps = (_, _, w) =>
{
    nint handle = Webview.GetWindow(w);
    Webview.Hide(handle);
    Console.WriteLine($"Window hidden: visible={Yes(Webview.IsVisible(handle))}");
    Webview.Show(handle);
    Console.WriteLine($"Window shown: visible={Yes(Webview.IsVisible(handle))}");
    Webview.Minimize(handle);
    Console.WriteLine($"Window minimized: minimized={Yes(Webview.IsMinimized(handle))}");
    Webview.Restore(handle);
    Console.WriteLine($"Window restored: minimized={Yes(Webview.IsMinimized(handle))} maximized={Yes(Webview.IsMaximized(handle))}");
    Webview.Maximize(handle);
    Console.WriteLine($"Window maximized: maximized={Yes(Webview.IsMaximized(handle))}");
    Webview.Restore(handle);
    Console.WriteLine($"Window restored: minimized={Yes(Webview.IsMinimized(handle))} maximized={Yes(Webview.IsMaximized(handle))}");
    Webview.Move(handle, 100, 80);
    Console.WriteLine($"Window moved: x={Webview.GetX(handle)} y={Webview.GetY(handle)}");
    Webview.Resize(handle, 640, 480);
    Console.WriteLine($"Window resized: width={Webview.GetWidth(handle)} height={Webview.GetHeight(handle)}");
    Webview.Eval(w, "setTimeout(uiTerminate, 1000)");
};

// The three buttons of the page.
Webview.Callback maximize = (_, _, w) =>
{
    nint handle = Webview.GetWindow(w);
    if (Webview.IsMaximized(handle) != 0) Webview.Restore(handle);
    else Webview.Maximize(handle);
};
Webview.Callback minimize = (_, _, w) => Webview.Minimize(Webview.GetWindow(w));
Webview.Callback terminate = (_, _, w) => Webview.Terminate(w);
Webview.SetTitle(window, "Universal Window Manager");
Webview.SetSize(window, 800, 600, 0);
Webview.Bind(window, "runSteps", runSteps, window);
Webview.Bind(window, "uiMaximize", maximize, window);
Webview.Bind(window, "uiMinimize", minimize, window);
Webview.Bind(window, "uiTerminate", terminate, window);
Webview.Init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
Webview.SetHtml(window, html);
Console.WriteLine("Window created: Universal Window Manager");
nint handle = Webview.GetWindow(window);
Webview.Run(window); // until terminate ends it
Webview.Destroy(window);
foreach (object callback in new[] { runSteps, maximize, minimize, terminate }) GC.KeepAlive(callback); // the library held only pointers
Console.WriteLine($"Window closed: exists={Yes(Webview.Exists(handle))}");
return 0;

static class Webview
{
    public delegate void Callback(nint id, nint arguments, nint window);
    [DllImport("webview", EntryPoint = "webview_create")] public static extern nint Create(int debug, nint parent);
    [DllImport("webview", EntryPoint = "webview_destroy")] public static extern int Destroy(nint window);
    [DllImport("webview", EntryPoint = "webview_run")] public static extern int Run(nint window);
    [DllImport("webview", EntryPoint = "webview_terminate")] public static extern int Terminate(nint window);
    [DllImport("webview", EntryPoint = "webview_set_title")]
    public static extern int SetTitle(nint window, [MarshalAs(UnmanagedType.LPUTF8Str)] string title);
    [DllImport("webview", EntryPoint = "webview_set_size")] public static extern int SetSize(nint window, int width, int height, int hint);
    [DllImport("webview", EntryPoint = "webview_bind")]
    public static extern int Bind(nint window, [MarshalAs(UnmanagedType.LPUTF8Str)] string name, Callback function, nint argument);
    [DllImport("webview", EntryPoint = "webview_init")]
    public static extern int Init(nint window, [MarshalAs(UnmanagedType.LPUTF8Str)] string script);
    [DllImport("webview", EntryPoint = "webview_set_html")]
    public static extern int SetHtml(nint window, [MarshalAs(UnmanagedType.LPUTF8Str)] string html);
    [DllImport("webview", EntryPoint = "webview_get_window")] public static extern nint GetWindow(nint window);
    [DllImport("webview", EntryPoint = "webview_eval")]
    public static extern int Eval(nint window, [MarshalAs(UnmanagedType.LPUTF8Str)] string script);
    // These functions are in window.cc, which verify.ts builds into the library.
    [DllImport("webview", EntryPoint = "window_visible")] public static extern int IsVisible(nint handle);
    [DllImport("webview", EntryPoint = "window_minimized")] public static extern int IsMinimized(nint handle);
    [DllImport("webview", EntryPoint = "window_maximized")] public static extern int IsMaximized(nint handle);
    [DllImport("webview", EntryPoint = "window_x")] public static extern int GetX(nint handle);
    [DllImport("webview", EntryPoint = "window_y")] public static extern int GetY(nint handle);
    [DllImport("webview", EntryPoint = "window_width")] public static extern int GetWidth(nint handle);
    [DllImport("webview", EntryPoint = "window_height")] public static extern int GetHeight(nint handle);
    [DllImport("webview", EntryPoint = "window_exists")] public static extern int Exists(nint handle);
    [DllImport("webview", EntryPoint = "window_hide")] public static extern void Hide(nint handle);
    [DllImport("webview", EntryPoint = "window_show")] public static extern void Show(nint handle);
    [DllImport("webview", EntryPoint = "window_minimize")] public static extern void Minimize(nint handle);
    [DllImport("webview", EntryPoint = "window_maximize")] public static extern void Maximize(nint handle);
    [DllImport("webview", EntryPoint = "window_restore")] public static extern void Restore(nint handle);
    [DllImport("webview", EntryPoint = "window_move")] public static extern void Move(nint handle, int x, int y);
    [DllImport("webview", EntryPoint = "window_resize")] public static extern void Resize(nint handle, int width, int height);
}
