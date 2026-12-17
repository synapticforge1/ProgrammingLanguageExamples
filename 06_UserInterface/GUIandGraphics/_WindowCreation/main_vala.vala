// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (Rosetta Code has no Vala solution; D67: a real X11 window in WSL (WSLg), calling libX11 through dlopen because the Vala environment here has no GTK and no X11 headers). Task text: GFDL 1.3. See ATTRIBUTION.md.

[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string name, int flags);
[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* handle, string name);

[CCode (has_target = false)]
delegate void* OpenDisplayFn (string? name);
[CCode (has_target = false)]
delegate ulong RootFn (void* d);
[CCode (has_target = false)]
delegate ulong CreateFn (void* d, ulong parent, int x, int y, uint w, uint h, uint border, ulong bcolor, ulong bg);
[CCode (has_target = false)]
delegate int StoreNameFn (void* d, ulong win, string name);
[CCode (has_target = false)]
delegate int FetchNameFn (void* d, ulong win, out char* name);
[CCode (has_target = false)]
delegate int WinFn (void* d, ulong win);
[CCode (has_target = false)]
delegate int SyncFn (void* d, int discard);
[CCode (has_target = false)]
delegate int AttrFn (void* d, ulong win, void* attrs);
[CCode (has_target = false)]
delegate int ErrorFn (void* d, void* event);
[CCode (has_target = false)]
delegate void* SetErrorFn (ErrorFn handler);
[CCode (has_target = false)]
delegate int CloseFn (void* d);

bool bad_window = false;

int on_error (void* d, void* event) {
    bad_window = true;
    return 0;
}

void main () {
    void* x11 = dlopen ("libX11.so.6", 2);   // RTLD_NOW
    if (x11 == null) {
        print ("Window not created\n");
        return;
    }
    var open_display = (OpenDisplayFn) dlsym (x11, "XOpenDisplay");
    var default_root = (RootFn) dlsym (x11, "XDefaultRootWindow");
    var create_window = (CreateFn) dlsym (x11, "XCreateSimpleWindow");
    var store_name = (StoreNameFn) dlsym (x11, "XStoreName");
    var fetch_name = (FetchNameFn) dlsym (x11, "XFetchName");
    var map_window = (WinFn) dlsym (x11, "XMapWindow");
    var sync = (SyncFn) dlsym (x11, "XSync");
    var destroy_window = (WinFn) dlsym (x11, "XDestroyWindow");
    var get_attributes = (AttrFn) dlsym (x11, "XGetWindowAttributes");
    var set_error_handler = (SetErrorFn) dlsym (x11, "XSetErrorHandler");
    var close_display = (CloseFn) dlsym (x11, "XCloseDisplay");

    // Asking about a destroyed window raises BadWindow; the handler records it.
    set_error_handler (on_error);

    void* display = open_display (null);
    if (display == null) {
        print ("Window not created\n");
        return;
    }
    ulong win = create_window (display, default_root (display), 100, 100, 400, 300, 0, 0, 0xFFFFFF);
    store_name (display, win, "Hello");
    map_window (display, win);
    sync (display, 0);

    char* name = null;
    fetch_name (display, win, out name);
    print ("Window created: %s\n", (string) name);

    // keep the window open for about a second
    Thread.usleep (1000000);

    destroy_window (display, win);   // the window goes away
    sync (display, 0);
    uint8[] attrs = new uint8[256];
    get_attributes (display, win, attrs);
    sync (display, 0);
    print ("%s\n", bad_window ? "Window closed" : "Window still open");
    close_display (display);
}
