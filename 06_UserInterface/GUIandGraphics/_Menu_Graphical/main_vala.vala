// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
[CCode (has_target = false)]
delegate void Callback (string id, string arguments, void* window);
[CCode (cname = "webview_create")]
extern void* webview_create (int debug, void* parent);
[CCode (cname = "webview_destroy")]
extern int webview_destroy (void* window);
[CCode (cname = "webview_run")]
extern int webview_run (void* window);
[CCode (cname = "webview_terminate")]
extern int webview_terminate (void* window);
[CCode (cname = "webview_set_title")]
extern int webview_set_title (void* window, string title);
[CCode (cname = "webview_set_size")]
extern int webview_set_size (void* window, int width, int height, int hint);
[CCode (cname = "webview_bind")]
extern int webview_bind (void* window, string name, Callback function, void* argument);
[CCode (cname = "webview_init")]
extern int webview_init (void* window, string script);
[CCode (cname = "webview_set_html")]
extern int webview_set_html (void* window, string html);

// The page's arguments arrive as a JSON list, here ["..."].
string first (string arguments) {
    return arguments.substring (2, arguments.length - 4);
}

void print_line (string id, string arguments, void* unused) {
    print ("%s\n", first (arguments));
}

void submit (string id, string arguments, void* window) {
    print ("You chose : %s\n", first (arguments));
    webview_terminate (window);
}

int main () {
    string html;
    try {
        FileUtils.get_contents ("rsc/index.html", out html);
    } catch (FileError e) {
        print ("%s\n", e.message);
        return 1;
    }
    void* window = webview_create (0, null);
    if (window == null) {
        print ("Window not created\n");
        return 1;
    }
    webview_set_title (window, "M E N U");
    webview_set_size (window, 500, 450, 0);
    webview_bind (window, "printLine", print_line, window);
    webview_bind (window, "uiSubmit", submit, window);
    webview_init (window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });");
    webview_set_html (window, html);
    print ("Window created: M E N U\n");
    webview_run (window); // until submit ends it
    webview_destroy (window);
    print ("Window closed\n");
    return 0;
}
