// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code's D solution uses the dglut library, which is not used here; D67: Win32 window and WGL through druntime). Task text: GFDL 1.3. See ATTRIBUTION.md.
import core.sys.windows.windows;
import core.thread : Thread;
import core.time : msecs;
import std.stdio;
import std.math : abs;
import std.utf : toUTF16z;

pragma(lib, "user32");
pragma(lib, "gdi32");
pragma(lib, "opengl32");

enum GL_COLOR_BUFFER_BIT = 0x4000, GL_DEPTH_BUFFER_BIT = 0x100, GL_SMOOTH = 0x1D01, GL_TRIANGLES = 4,
     GL_PROJECTION = 0x1701, GL_MODELVIEW = 0x1700, GL_RGB = 0x1907, GL_UNSIGNED_BYTE = 0x1401,
     GL_VIEWPORT = 0x0BA2;

extern (Windows) nothrow @nogc
{
    HGLRC wglCreateContext(HDC hdc);
    BOOL wglMakeCurrent(HDC hdc, HGLRC rc);
    BOOL wglDeleteContext(HGLRC rc);
    void glClearColor(float r, float g, float b, float a);
    void glClear(uint mask);
    void glShadeModel(uint mode);
    void glLoadIdentity();
    void glTranslatef(float x, float y, float z);
    void glBegin(uint mode);
    void glEnd();
    void glColor3f(float r, float g, float b);
    void glVertex2f(float x, float y);
    void glFlush();
    void glViewport(int x, int y, int w, int h);
    void glMatrixMode(uint mode);
    void glOrtho(double l, double r, double b, double t, double n, double f);
    void glReadPixels(int x, int y, int w, int h, uint format, uint type, void* data);
    void glGetIntegerv(uint name, int* data);
}

void paint()
{
    glClearColor(0.2f, 0.2f, 0.2f, 0.0f);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

    glShadeModel(GL_SMOOTH);

    glLoadIdentity();
    glTranslatef(-15.0f, -15.0f, 0.0f);

    glBegin(GL_TRIANGLES);
    glColor3f(1.0f, 0.0f, 0.0f);
    glVertex2f(0.0f, 0.0f);
    glColor3f(0.0f, 1.0f, 0.0f);
    glVertex2f(30.0f, 0.0f);
    glColor3f(0.0f, 0.0f, 1.0f);
    glVertex2f(0.0f, 30.0f);
    glEnd();

    glFlush();
}

void reshape(int width, int height)
{
    glViewport(0, 0, width, height);
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
    glMatrixMode(GL_MODELVIEW);
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
int[3] pixel(int x, int y)
{
    ubyte[4] p;
    glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p.ptr);
    return [p[0], p[1], p[2]];
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
string name(int[3] c)
{
    int r = c[0], g = c[1], b = c[2];
    if (r > 192 && g < 64 && b < 64) return "red";
    if (g > 192 && r < 64 && b < 64) return "green";
    if (b > 192 && r < 64 && g < 64) return "blue";
    if (abs(r - g) <= 4 && abs(g - b) <= 4 && r > 70 && r < 100) return "grey";
    return "other";
}

int main()
{
    // A window class whose window procedure is the system's default one, so no callback is needed.
    HINSTANCE inst = GetModuleHandleW(null);
    auto cls = "GLTriangle".toUTF16z;
    WNDCLASSW wc;
    wc.lpfnWndProc = &DefWindowProcW;
    wc.hInstance = inst;
    wc.lpszClassName = cls;
    RegisterClassW(&wc);
    RECT r = RECT(0, 0, 640, 480);
    AdjustWindowRect(&r, WS_OVERLAPPEDWINDOW, FALSE);
    HWND hwnd = CreateWindowExW(0, cls, "Triangle".toUTF16z, WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100,
                                r.right - r.left, r.bottom - r.top, null, null, inst, null);
    writeln("Window created: Triangle");

    HDC hdc = GetDC(hwnd);
    PIXELFORMATDESCRIPTOR pfd;
    pfd.nSize = PIXELFORMATDESCRIPTOR.sizeof;
    pfd.nVersion = 1;
    pfd.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
    pfd.iPixelType = PFD_TYPE_RGBA;
    pfd.cColorBits = 32;
    pfd.cDepthBits = 24;
    SetPixelFormat(hdc, ChoosePixelFormat(hdc, &pfd), &pfd);
    HGLRC rc = wglCreateContext(hdc);
    wglMakeCurrent(hdc, rc);
    writeln(rc !is null ? "OpenGL context created" : "OpenGL context failed");

    reshape(640, 480);
    int[4] viewport;
    int[3] red, green, blue, centre, outside;
    foreach (frame; 0 .. 60)
    {
        paint();
        if (frame == 0)
        {
            glGetIntegerv(GL_VIEWPORT, viewport.ptr);
            red = pixel(170, 130);
            green = pixel(460, 125);
            blue = pixel(165, 340);
            centre = pixel(267, 200);
            outside = pixel(600, 400);
        }
        SwapBuffers(hdc);
        MSG msg;
        while (PeekMessageW(&msg, null, 0, 0, PM_REMOVE)) DispatchMessageW(&msg);
        Thread.sleep(16.msecs);
    }
    writefln("Viewport: %d %d %d %d", viewport[0], viewport[1], viewport[2], viewport[3]);
    writefln("Pixel near red vertex: %s", name(red));
    writefln("Pixel near green vertex: %s", name(green));
    writefln("Pixel near blue vertex: %s", name(blue));
    writefln("Pixel at centroid: %s", name(centre));
    writefln("Pixel outside triangle: %d %d %d", outside[0], outside[1], outside[2]);

    wglMakeCurrent(null, null);
    wglDeleteContext(rc);
    ReleaseDC(hwnd, hdc);
    DestroyWindow(hwnd);
    writeln("Window closed");
    return 0;
}
