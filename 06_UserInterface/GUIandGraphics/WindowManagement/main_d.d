// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
import std.file : readText;
import std.stdio : writefln, writeln;
import std.string : toStringz;

extern (C)
{
    alias Callback = void function(const(char)* id, const(char)* arguments, void* window);
    void* webview_create(int debugMode, void* parent);
    int webview_destroy(void* window);
    int webview_run(void* window);
    int webview_terminate(void* window);
    int webview_set_title(void* window, const(char)* title);
    int webview_set_size(void* window, int width, int height, int hint);
    int webview_bind(void* window, const(char)* name, Callback callback, void* argument);
    int webview_init(void* window, const(char)* script);
    int webview_set_html(void* window, const(char)* html);
    void* webview_get_window(void* window);
    int webview_eval(void* window, const(char)* script);
    // These functions are in window.cc, which verify.ts builds into the library.
    int window_visible(void* handle);
    int window_minimized(void* handle);
    int window_maximized(void* handle);
    int window_x(void* handle);
    int window_y(void* handle);
    int window_width(void* handle);
    int window_height(void* handle);
    int window_exists(void* handle);
    void window_hide(void* handle);
    void window_show(void* handle);
    void window_minimize(void* handle);
    void window_maximize(void* handle);
    void window_restore(void* handle);
    void window_move(void* handle, int x, int y);
    void window_resize(void* handle, int width, int height);
}

// Does each thing once and prints what the system then reports.
extern (C) void runSteps(const(char)* id, const(char)* arguments, void* window)
{
    void* handle = webview_get_window(window);
    window_hide(handle);
    writefln("Window hidden: visible=%s", window_visible(handle) != 0);
    window_show(handle);
    writefln("Window shown: visible=%s", window_visible(handle) != 0);
    window_minimize(handle);
    writefln("Window minimized: minimized=%s", window_minimized(handle) != 0);
    window_restore(handle);
    writefln("Window restored: minimized=%s maximized=%s", window_minimized(handle) != 0, window_maximized(handle) != 0);
    window_maximize(handle);
    writefln("Window maximized: maximized=%s", window_maximized(handle) != 0);
    window_restore(handle);
    writefln("Window restored: minimized=%s maximized=%s", window_minimized(handle) != 0, window_maximized(handle) != 0);
    window_move(handle, 100, 80);
    writefln("Window moved: x=%s y=%s", window_x(handle), window_y(handle));
    window_resize(handle, 640, 480);
    writefln("Window resized: width=%s height=%s", window_width(handle), window_height(handle));
    webview_eval(window, "setTimeout(uiTerminate, 1000)");
}

// The three buttons of the page.
extern (C) void maximize(const(char)* id, const(char)* arguments, void* window)
{
    void* handle = webview_get_window(window);
    if (window_maximized(handle) != 0)
        window_restore(handle);
    else
        window_maximize(handle);
}

extern (C) void minimize(const(char)* id, const(char)* arguments, void* window)
{
    window_minimize(webview_get_window(window));
}

extern (C) void terminate(const(char)* id, const(char)* arguments, void* window)
{
    webview_terminate(window);
}

int main()
{
    const html = readText("rsc/index.html").toStringz;
    void* window = webview_create(0, null);
    if (window is null)
    {
        writeln("Window not created");
        return 1;
    }
    webview_set_title(window, "Universal Window Manager");
    webview_set_size(window, 800, 600, 0);
    webview_bind(window, "runSteps", &runSteps, window);
    webview_bind(window, "uiMaximize", &maximize, window);
    webview_bind(window, "uiMinimize", &minimize, window);
    webview_bind(window, "uiTerminate", &terminate, window);
    webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
    webview_set_html(window, html);
    writeln("Window created: Universal Window Manager");
    void* handle = webview_get_window(window);
    webview_run(window); // until terminate ends it
    webview_destroy(window);
    writeln("Window closed: exists=", window_exists(handle) != 0);
    return 0;
}
