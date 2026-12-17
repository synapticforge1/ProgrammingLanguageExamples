// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no Vala solution), with X11 and GLX (WSLg) loaded by dlopen in place of Win32 and WGL, closing itself after about a second (D67). Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string name, int flags);
[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);
[CCode (cname = "usleep", cheader_filename = "unistd.h")]
extern int usleep (uint usec);

[CCode (has_target = false)]
delegate void* OpenDisplayFn (void* name);
[CCode (has_target = false)]
delegate ulong DefaultRootFn (void* dpy);
[CCode (has_target = false)]
delegate int DefaultScreenFn (void* dpy);
[CCode (has_target = false)]
delegate ulong CreateColormapFn (void* dpy, ulong root, void* visual, int alloc);
[CCode (has_target = false)]
delegate ulong CreateWindowFn (void* dpy, ulong root, int x, int y, uint w, uint h, uint border, int depth, uint cls, void* visual, ulong mask, void* attrs);
[CCode (has_target = false)]
delegate int StoreNameFn (void* dpy, ulong win, string name);
[CCode (has_target = false)]
delegate int WindowFn (void* dpy, ulong win);
[CCode (has_target = false)]
delegate int SyncFn (void* dpy, int discard);
[CCode (has_target = false)]
delegate int PendingFn (void* dpy);
[CCode (has_target = false)]
delegate int NextEventFn (void* dpy, void* event);
[CCode (has_target = false)]
delegate int DisplayFn (void* dpy);
[CCode (has_target = false)]
delegate void* ChooseVisualFn (void* dpy, int screen, int* attribs);
[CCode (has_target = false)]
delegate void* CreateContextFn (void* dpy, void* vi, void* share, int direct);
[CCode (has_target = false)]
delegate int MakeCurrentFn (void* dpy, ulong win, void* ctx);
[CCode (has_target = false)]
delegate void SwapBuffersFn (void* dpy, ulong win);
[CCode (has_target = false)]
delegate void DestroyContextFn (void* dpy, void* ctx);
[CCode (has_target = false)]
delegate void ClearColorFn (float r, float g, float b, float a);
[CCode (has_target = false)]
delegate void UintFn (uint v);
[CCode (has_target = false)]
delegate void VoidFn ();
[CCode (has_target = false)]
delegate void Float3Fn (float x, float y, float z);
[CCode (has_target = false)]
delegate void Float2Fn (float x, float y);
[CCode (has_target = false)]
delegate void ViewportFn (int x, int y, int w, int h);
[CCode (has_target = false)]
delegate void OrthoFn (double l, double r, double b, double t, double n, double f);
[CCode (has_target = false)]
delegate void ReadPixelsFn (int x, int y, int w, int h, uint format, uint type, void* data);
[CCode (has_target = false)]
delegate void GetIntegervFn (uint name, int* data);

const uint GL_COLOR_BUFFER_BIT = 0x4000;
const uint GL_DEPTH_BUFFER_BIT = 0x100;
const uint GL_SMOOTH = 0x1D01;
const uint GL_TRIANGLES = 4;
const uint GL_PROJECTION = 0x1701;
const uint GL_MODELVIEW = 0x1700;
const uint GL_RGB = 0x1907;
const uint GL_UNSIGNED_BYTE = 0x1401;
const uint GL_VIEWPORT = 0x0BA2;

ClearColorFn glClearColor;
UintFn glClear;
UintFn glShadeModel;
VoidFn glLoadIdentity;
Float3Fn glTranslatef;
UintFn glBegin;
VoidFn glEnd;
Float3Fn glColor3f;
Float2Fn glVertex2f;
VoidFn glFlush;
ViewportFn glViewport;
UintFn glMatrixMode;
OrthoFn glOrtho;
ReadPixelsFn glReadPixels;
GetIntegervFn glGetIntegerv;

void paint () {
    glClearColor (0.2f, 0.2f, 0.2f, 0.0f);
    glClear (GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

    glShadeModel (GL_SMOOTH);

    glLoadIdentity ();
    glTranslatef (-15.0f, -15.0f, 0.0f);

    glBegin (GL_TRIANGLES);
    glColor3f (1.0f, 0.0f, 0.0f);
    glVertex2f (0.0f, 0.0f);
    glColor3f (0.0f, 1.0f, 0.0f);
    glVertex2f (30.0f, 0.0f);
    glColor3f (0.0f, 0.0f, 1.0f);
    glVertex2f (0.0f, 30.0f);
    glEnd ();

    glFlush ();
}

void reshape (int width, int height) {
    glViewport (0, 0, width, height);
    glMatrixMode (GL_PROJECTION);
    glLoadIdentity ();
    glOrtho (-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
    glMatrixMode (GL_MODELVIEW);
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
int[] pixel (int x, int y) {
    uint8[] p = new uint8[4];
    glReadPixels (x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p);
    return { p[0], p[1], p[2] };
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
string name (int[] c) {
    int r = c[0], g = c[1], b = c[2];
    if (r > 192 && g < 64 && b < 64) return "red";
    if (g > 192 && r < 64 && b < 64) return "green";
    if (b > 192 && r < 64 && g < 64) return "blue";
    if ((r - g).abs () <= 4 && (g - b).abs () <= 4 && r > 70 && r < 100) return "grey";
    return "other";
}

void main () {
    void* x11 = dlopen ("libX11.so.6", 2);
    void* lib = dlopen ("libGL.so.1", 2);
    var openDisplay = (OpenDisplayFn) dlsym (x11, "XOpenDisplay");
    var defaultRoot = (DefaultRootFn) dlsym (x11, "XDefaultRootWindow");
    var defaultScreen = (DefaultScreenFn) dlsym (x11, "XDefaultScreen");
    var createColormap = (CreateColormapFn) dlsym (x11, "XCreateColormap");
    var createWindow = (CreateWindowFn) dlsym (x11, "XCreateWindow");
    var storeName = (StoreNameFn) dlsym (x11, "XStoreName");
    var mapWindow = (WindowFn) dlsym (x11, "XMapWindow");
    var sync = (SyncFn) dlsym (x11, "XSync");
    var pending = (PendingFn) dlsym (x11, "XPending");
    var nextEvent = (NextEventFn) dlsym (x11, "XNextEvent");
    var destroyWindow = (WindowFn) dlsym (x11, "XDestroyWindow");
    var closeDisplay = (DisplayFn) dlsym (x11, "XCloseDisplay");
    var chooseVisual = (ChooseVisualFn) dlsym (lib, "glXChooseVisual");
    var createContext = (CreateContextFn) dlsym (lib, "glXCreateContext");
    var makeCurrent = (MakeCurrentFn) dlsym (lib, "glXMakeCurrent");
    var swapBuffers = (SwapBuffersFn) dlsym (lib, "glXSwapBuffers");
    var destroyContext = (DestroyContextFn) dlsym (lib, "glXDestroyContext");
    glClearColor = (ClearColorFn) dlsym (lib, "glClearColor");
    glClear = (UintFn) dlsym (lib, "glClear");
    glShadeModel = (UintFn) dlsym (lib, "glShadeModel");
    glLoadIdentity = (VoidFn) dlsym (lib, "glLoadIdentity");
    glTranslatef = (Float3Fn) dlsym (lib, "glTranslatef");
    glBegin = (UintFn) dlsym (lib, "glBegin");
    glEnd = (VoidFn) dlsym (lib, "glEnd");
    glColor3f = (Float3Fn) dlsym (lib, "glColor3f");
    glVertex2f = (Float2Fn) dlsym (lib, "glVertex2f");
    glFlush = (VoidFn) dlsym (lib, "glFlush");
    glViewport = (ViewportFn) dlsym (lib, "glViewport");
    glMatrixMode = (UintFn) dlsym (lib, "glMatrixMode");
    glOrtho = (OrthoFn) dlsym (lib, "glOrtho");
    glReadPixels = (ReadPixelsFn) dlsym (lib, "glReadPixels");
    glGetIntegerv = (GetIntegervFn) dlsym (lib, "glGetIntegerv");

    void* dpy = openDisplay (null);
    if (dpy == null) {
        print ("No X display\n");
        return;
    }
    int screen = defaultScreen (dpy);
    ulong root = defaultRoot (dpy);
    // GLX_RGBA, GLX_DOUBLEBUFFER, GLX_DEPTH_SIZE 24, None
    int[] attribs = { 4, 5, 12, 24, 0 };
    void* vi = chooseVisual (dpy, screen, attribs);
    // XVisualInfo: Visual *visual at 0, int depth at 20
    void* visual = *((void**) vi);
    int depth = *((int*) ((uint8*) vi + 20));
    ulong colormap = createColormap (dpy, root, visual, 0);
    // XSetWindowAttributes: border_pixel at 24, colormap at 96
    uint8[] attrs = new uint8[112];
    *((ulong*) ((uint8*) attrs + 96)) = colormap;
    // InputOutput = 1; CWBorderPixel | CWColormap
    ulong win = createWindow (dpy, root, 0, 0, 640, 480, 0, depth, 1, visual, (1 << 3) | (1 << 13), attrs);
    storeName (dpy, win, "Triangle");
    mapWindow (dpy, win);
    sync (dpy, 0);
    print ("Window created: Triangle\n");

    void* rc = createContext (dpy, vi, null, 1);
    makeCurrent (dpy, win, rc);
    print (rc != null ? "OpenGL context created\n" : "OpenGL context failed\n");

    reshape (640, 480);
    int[] viewport = new int[4];
    int[,] points = { { 170, 130 }, { 460, 125 }, { 165, 340 }, { 267, 200 }, { 600, 400 } };
    int[] red = {}, green = {}, blue = {}, centre = {}, outside = {};
    uint8[] event = new uint8[192];
    for (int frame = 0; frame < 60; frame++) {
        paint ();
        if (frame == 0) {
            glGetIntegerv (GL_VIEWPORT, viewport);
            red = pixel (points[0, 0], points[0, 1]);
            green = pixel (points[1, 0], points[1, 1]);
            blue = pixel (points[2, 0], points[2, 1]);
            centre = pixel (points[3, 0], points[3, 1]);
            outside = pixel (points[4, 0], points[4, 1]);
        }
        swapBuffers (dpy, win);
        while (pending (dpy) > 0) {
            nextEvent (dpy, event);
        }
        usleep (16000);
    }
    print ("Viewport: %d %d %d %d\n", viewport[0], viewport[1], viewport[2], viewport[3]);
    print ("Pixel near red vertex: %s\n", name (red));
    print ("Pixel near green vertex: %s\n", name (green));
    print ("Pixel near blue vertex: %s\n", name (blue));
    print ("Pixel at centroid: %s\n", name (centre));
    print ("Pixel outside triangle: %d %d %d\n", outside[0], outside[1], outside[2]);

    makeCurrent (dpy, 0, null);
    destroyContext (dpy, rc);
    destroyWindow (dpy, win);
    closeDisplay (dpy);
    print ("Window closed\n");
}
