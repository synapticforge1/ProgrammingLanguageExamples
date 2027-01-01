// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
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
const(char)[] first(const(char)* arguments)
{
    const text = arguments.fromStringz;
    return text[2 .. $ - 2];
}

extern (C) void printLine(const(char)* id, const(char)* arguments, void* unused)
{
    writeln(first(arguments));
}

extern (C) void submit(const(char)* id, const(char)* arguments, void* window)
{
    writeln("You chose : ", first(arguments));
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
    webview_set_title(window, "M E N U");
    webview_set_size(window, 500, 450, 0);
    webview_bind(window, "printLine", &printLine, window);
    webview_bind(window, "uiSubmit", &submit, window);
    webview_init(window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });");
    webview_set_html(window, html);
    writeln("Window created: M E N U");
    webview_run(window); // until submit ends it
    webview_destroy(window);
    writeln("Window closed");
    return 0;
}
