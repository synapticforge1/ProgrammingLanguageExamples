// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
import std.algorithm : findSplit;
import std.conv : to;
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

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
extern (C) void submit(const(char)* id, const(char)* arguments, void* window)
{
    const all = arguments.fromStringz;
    const parts = all[2 .. $ - 2].findSplit(`","`);
    writeln("String entered: ", parts[2]);
    writeln("Integer entered: ", parts[0].to!int);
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
    webview_set_title(window, "Input Example");
    webview_set_size(window, 400, 300, 0);
    webview_bind(window, "uiSubmit", &submit, window);
    webview_init(window, "window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });");
    webview_set_html(window, html);
    writeln("Window created");
    webview_run(window); // until submit ends it
    webview_destroy(window);
    writeln("Window closed");
    return 0;
}
