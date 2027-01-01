// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
import std.file : readText;
import std.stdio : writeln;
import std.string : fromStringz, toStringz;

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
}

// The page's arguments arrive as a JSON list, here ["..."].
extern (C) void closeWindow(const(char)* id, const(char)* arguments, void* window)
{
    const text = arguments.fromStringz;
    writeln("The page shows: ", text[2 .. $ - 2]);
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
    webview_set_title(window, "Hello");
    webview_set_size(window, 800, 600, 0);
    webview_bind(window, "closeWindow", &closeWindow, window);
    webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));");
    webview_set_html(window, html);
    writeln("Window created: Hello");
    webview_run(window); // until closeWindow ends it
    webview_destroy(window);
    writeln("Window closed");
    return 0;
}
