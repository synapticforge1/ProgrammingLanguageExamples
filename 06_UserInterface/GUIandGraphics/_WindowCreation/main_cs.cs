// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
using System.Reflection;
using System.Runtime.InteropServices;

// verify.ts gives the path of the library it built; otherwise .NET looks for it by name.
NativeLibrary.SetDllImportResolver(Assembly.GetExecutingAssembly(), (name, _, _) =>
    NativeLibrary.TryLoad(Environment.GetEnvironmentVariable("EXAMPLE_LIBRARY") ?? name, out nint library) ? library : 0);

string html = File.ReadAllText("rsc/index.html");
nint window = Webview.Create(0, 0);
if (window == 0) { Console.WriteLine("Window not created"); return 1; }

// The page's arguments arrive as a JSON list, here ["..."].
Webview.Callback closeWindow = (_, arguments, w) =>
{
    string text = Marshal.PtrToStringUTF8(arguments)!;
    Console.WriteLine($"The page shows: {text[2..^2]}");
    Webview.Terminate(w);
};
Webview.SetTitle(window, "Hello");
Webview.SetSize(window, 800, 600, 0);
Webview.Bind(window, "closeWindow", closeWindow, window);
Webview.Init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));");
Webview.SetHtml(window, html);
Console.WriteLine("Window created: Hello");
Webview.Run(window); // until closeWindow ends it
Webview.Destroy(window);
GC.KeepAlive(closeWindow); // the library held only a pointer to it
Console.WriteLine("Window closed");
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
}
