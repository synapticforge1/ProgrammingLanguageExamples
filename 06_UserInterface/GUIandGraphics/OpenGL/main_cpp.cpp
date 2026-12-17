// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The Win32 and OpenGL functions are loaded at run time so `zig run main_cpp.cpp -lc++` needs no import library.
#include <cstdio>
#include <cstdlib>
#include <windows.h>

static HMODULE gl32;
template <typename F> static F load(HMODULE m, const char *name) {
    return reinterpret_cast<F>(reinterpret_cast<void *>(GetProcAddress(m, name)));
}

static void (WINAPI *glClearColor)(float, float, float, float);
static void (WINAPI *glClear)(unsigned);
static void (WINAPI *glShadeModel)(unsigned);
static void (WINAPI *glLoadIdentity)();
static void (WINAPI *glTranslatef)(float, float, float);
static void (WINAPI *glBegin)(unsigned);
static void (WINAPI *glEnd)();
static void (WINAPI *glColor3f)(float, float, float);
static void (WINAPI *glVertex2f)(float, float);
static void (WINAPI *glFlush)();
static void (WINAPI *glViewport)(int, int, int, int);
static void (WINAPI *glMatrixMode)(unsigned);
static void (WINAPI *glOrtho)(double, double, double, double, double, double);
static void (WINAPI *glReadPixels)(int, int, int, int, unsigned, unsigned, void *);
static void (WINAPI *glGetIntegerv)(unsigned, int *);

constexpr unsigned GL_COLOR_BUFFER_BIT = 0x4000, GL_DEPTH_BUFFER_BIT = 0x100, GL_SMOOTH = 0x1D01, GL_TRIANGLES = 4,
                   GL_PROJECTION = 0x1701, GL_MODELVIEW = 0x1700, GL_RGB = 0x1907, GL_UNSIGNED_BYTE = 0x1401,
                   GL_VIEWPORT = 0x0BA2;

void paint() {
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

void reshape(int width, int height) {
    glViewport(0, 0, width, height);
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
    glMatrixMode(GL_MODELVIEW);
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
static void pixel(int x, int y, int rgb[3]) {
    unsigned char p[3];
    glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p);
    rgb[0] = p[0]; rgb[1] = p[1]; rgb[2] = p[2];
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
static const char *name(const int rgb[3]) {
    if (rgb[0] > 192 && rgb[1] < 64 && rgb[2] < 64) return "red";
    if (rgb[1] > 192 && rgb[0] < 64 && rgb[2] < 64) return "green";
    if (rgb[2] > 192 && rgb[0] < 64 && rgb[1] < 64) return "blue";
    if (std::abs(rgb[0] - rgb[1]) <= 4 && std::abs(rgb[1] - rgb[2]) <= 4 && rgb[0] > 70 && rgb[0] < 100) return "grey";
    return "other";
}

int main() {
    HMODULE user32 = LoadLibraryA("user32.dll");
    HMODULE gdi32 = LoadLibraryA("gdi32.dll");
    gl32 = LoadLibraryA("opengl32.dll");
    auto getModule = load<HINSTANCE(WINAPI *)(LPCWSTR)>(GetModuleHandleA("kernel32.dll"), "GetModuleHandleW");
    auto registerClass = load<ATOM(WINAPI *)(const WNDCLASSW *)>(user32, "RegisterClassW");
    auto adjustRect = load<BOOL(WINAPI *)(RECT *, DWORD, BOOL)>(user32, "AdjustWindowRect");
    auto createWindow = load<HWND(WINAPI *)(DWORD, LPCWSTR, LPCWSTR, DWORD, int, int, int, int, HWND, HMENU, HINSTANCE, LPVOID)>(user32, "CreateWindowExW");
    auto getDC = load<HDC(WINAPI *)(HWND)>(user32, "GetDC");
    auto peekMessage = load<BOOL(WINAPI *)(MSG *, HWND, UINT, UINT, UINT)>(user32, "PeekMessageW");
    auto dispatchMessage = load<LRESULT(WINAPI *)(const MSG *)>(user32, "DispatchMessageW");
    auto releaseDC = load<int(WINAPI *)(HWND, HDC)>(user32, "ReleaseDC");
    auto destroyWindow = load<BOOL(WINAPI *)(HWND)>(user32, "DestroyWindow");
    auto choosePixelFormat = load<int(WINAPI *)(HDC, const PIXELFORMATDESCRIPTOR *)>(gdi32, "ChoosePixelFormat");
    auto setPixelFormat = load<BOOL(WINAPI *)(HDC, int, const PIXELFORMATDESCRIPTOR *)>(gdi32, "SetPixelFormat");
    auto swapBuffers = load<BOOL(WINAPI *)(HDC)>(gdi32, "SwapBuffers");
    auto wglCreateContext = load<HGLRC(WINAPI *)(HDC)>(gl32, "wglCreateContext");
    auto wglMakeCurrent = load<BOOL(WINAPI *)(HDC, HGLRC)>(gl32, "wglMakeCurrent");
    auto wglDeleteContext = load<BOOL(WINAPI *)(HGLRC)>(gl32, "wglDeleteContext");
    glClearColor = load<decltype(glClearColor)>(gl32, "glClearColor");
    glClear = load<decltype(glClear)>(gl32, "glClear");
    glShadeModel = load<decltype(glShadeModel)>(gl32, "glShadeModel");
    glLoadIdentity = load<decltype(glLoadIdentity)>(gl32, "glLoadIdentity");
    glTranslatef = load<decltype(glTranslatef)>(gl32, "glTranslatef");
    glBegin = load<decltype(glBegin)>(gl32, "glBegin");
    glEnd = load<decltype(glEnd)>(gl32, "glEnd");
    glColor3f = load<decltype(glColor3f)>(gl32, "glColor3f");
    glVertex2f = load<decltype(glVertex2f)>(gl32, "glVertex2f");
    glFlush = load<decltype(glFlush)>(gl32, "glFlush");
    glViewport = load<decltype(glViewport)>(gl32, "glViewport");
    glMatrixMode = load<decltype(glMatrixMode)>(gl32, "glMatrixMode");
    glOrtho = load<decltype(glOrtho)>(gl32, "glOrtho");
    glReadPixels = load<decltype(glReadPixels)>(gl32, "glReadPixels");
    glGetIntegerv = load<decltype(glGetIntegerv)>(gl32, "glGetIntegerv");

    // A window class whose window procedure is the system's default one, so no callback is needed.
    HINSTANCE inst = getModule(nullptr);
    WNDCLASSW wc = {};
    wc.lpfnWndProc = load<WNDPROC>(user32, "DefWindowProcW");
    wc.hInstance = inst;
    wc.lpszClassName = L"GLTriangle";
    registerClass(&wc);
    RECT r = {0, 0, 640, 480};
    adjustRect(&r, WS_OVERLAPPEDWINDOW, FALSE);
    HWND hwnd = createWindow(0, L"GLTriangle", L"Triangle", WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100,
                             r.right - r.left, r.bottom - r.top, nullptr, nullptr, inst, nullptr);
    std::puts("Window created: Triangle");

    HDC hdc = getDC(hwnd);
    PIXELFORMATDESCRIPTOR pfd = {};
    pfd.nSize = sizeof pfd; pfd.nVersion = 1;
    pfd.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
    pfd.iPixelType = PFD_TYPE_RGBA; pfd.cColorBits = 32; pfd.cDepthBits = 24;
    setPixelFormat(hdc, choosePixelFormat(hdc, &pfd), &pfd);
    HGLRC rc = wglCreateContext(hdc);
    wglMakeCurrent(hdc, rc);
    std::puts(rc ? "OpenGL context created" : "OpenGL context failed");

    reshape(640, 480);
    int viewport[4] = {}, red[3] = {}, green[3] = {}, blue[3] = {}, centre[3] = {}, outside[3] = {};
    for (int frame = 0; frame < 60; frame++) {
        paint();
        if (frame == 0) {
            glGetIntegerv(GL_VIEWPORT, viewport);
            pixel(170, 130, red); pixel(460, 125, green); pixel(165, 340, blue);
            pixel(267, 200, centre); pixel(600, 400, outside);
        }
        swapBuffers(hdc);
        MSG msg;
        while (peekMessage(&msg, nullptr, 0, 0, 1)) dispatchMessage(&msg);
        Sleep(16);
    }
    std::printf("Viewport: %d %d %d %d\n", viewport[0], viewport[1], viewport[2], viewport[3]);
    std::printf("Pixel near red vertex: %s\n", name(red));
    std::printf("Pixel near green vertex: %s\n", name(green));
    std::printf("Pixel near blue vertex: %s\n", name(blue));
    std::printf("Pixel at centroid: %s\n", name(centre));
    std::printf("Pixel outside triangle: %d %d %d\n", outside[0], outside[1], outside[2]);

    wglMakeCurrent(nullptr, nullptr);
    wglDeleteContext(rc);
    releaseDC(hwnd, hdc);
    destroyWindow(hwnd);
    std::puts("Window closed");
    return EXIT_SUCCESS;
}
