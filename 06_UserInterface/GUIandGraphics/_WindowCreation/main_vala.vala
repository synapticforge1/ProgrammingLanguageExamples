// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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
void close_window (string id, string arguments, void* window) {
    print ("The page shows: %s\n", arguments.substring (2, arguments.length - 4));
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
    webview_set_title (window, "Hello");
    webview_set_size (window, 800, 600, 0);
    webview_bind (window, "closeWindow", close_window, window);
    webview_init (window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));");
    webview_set_html (window, html);
    print ("Window created: Hello\n");
    webview_run (window); // until close_window ends it
    webview_destroy (window);
    print ("Window closed\n");
    return 0;
}
