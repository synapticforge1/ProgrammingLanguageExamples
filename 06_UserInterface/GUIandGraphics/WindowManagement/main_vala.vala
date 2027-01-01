// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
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
[CCode (cname = "webview_get_window")]
extern void* webview_get_window (void* window);
[CCode (cname = "webview_eval")]
extern int webview_eval (void* window, string script);
// These functions are in window.cc, which verify.ts builds into the library.
[CCode (cname = "window_visible")]
extern int window_visible (void* handle);
[CCode (cname = "window_minimized")]
extern int window_minimized (void* handle);
[CCode (cname = "window_maximized")]
extern int window_maximized (void* handle);
[CCode (cname = "window_x")]
extern int window_x (void* handle);
[CCode (cname = "window_y")]
extern int window_y (void* handle);
[CCode (cname = "window_width")]
extern int window_width (void* handle);
[CCode (cname = "window_height")]
extern int window_height (void* handle);
[CCode (cname = "window_exists")]
extern int window_exists (void* handle);
[CCode (cname = "window_hide")]
extern void window_hide (void* handle);
[CCode (cname = "window_show")]
extern void window_show (void* handle);
[CCode (cname = "window_minimize")]
extern void window_minimize (void* handle);
[CCode (cname = "window_maximize")]
extern void window_maximize (void* handle);
[CCode (cname = "window_restore")]
extern void window_restore (void* handle);
[CCode (cname = "window_move")]
extern void window_move (void* handle, int x, int y);
[CCode (cname = "window_resize")]
extern void window_resize (void* handle, int width, int height);

string yes (int value) {
    return value != 0 ? "true" : "false";
}

// Does each thing once and prints what the system then reports.
void run_steps (string id, string arguments, void* window) {
    void* handle = webview_get_window (window);
    window_hide (handle);
    print ("Window hidden: visible=%s\n", yes (window_visible (handle)));
    window_show (handle);
    print ("Window shown: visible=%s\n", yes (window_visible (handle)));
    window_minimize (handle);
    print ("Window minimized: minimized=%s\n", yes (window_minimized (handle)));
    window_restore (handle);
    print ("Window restored: minimized=%s maximized=%s\n", yes (window_minimized (handle)), yes (window_maximized (handle)));
    window_maximize (handle);
    print ("Window maximized: maximized=%s\n", yes (window_maximized (handle)));
    window_restore (handle);
    print ("Window restored: minimized=%s maximized=%s\n", yes (window_minimized (handle)), yes (window_maximized (handle)));
    window_move (handle, 100, 80);
    print ("Window moved: x=%d y=%d\n", window_x (handle), window_y (handle));
    window_resize (handle, 640, 480);
    print ("Window resized: width=%d height=%d\n", window_width (handle), window_height (handle));
    webview_eval (window, "setTimeout(uiTerminate, 1000)");
}

// The three buttons of the page.
void maximize (string id, string arguments, void* window) {
    void* handle = webview_get_window (window);
    if (window_maximized (handle) != 0) window_restore (handle);
    else window_maximize (handle);
}

void minimize (string id, string arguments, void* window) {
    window_minimize (webview_get_window (window));
}

void terminate (string id, string arguments, void* window) {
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
    webview_set_title (window, "Universal Window Manager");
    webview_set_size (window, 800, 600, 0);
    webview_bind (window, "runSteps", run_steps, window);
    webview_bind (window, "uiMaximize", maximize, window);
    webview_bind (window, "uiMinimize", minimize, window);
    webview_bind (window, "uiTerminate", terminate, window);
    webview_init (window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
    webview_set_html (window, html);
    print ("Window created: Universal Window Manager\n");
    void* handle = webview_get_window (window);
    webview_run (window); // until terminate ends it
    webview_destroy (window);
    print ("Window closed: exists=%s\n", yes (window_exists (handle)));
    return 0;
}
