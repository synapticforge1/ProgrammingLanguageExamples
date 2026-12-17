// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Adapted from the Rosetta Code C solution (GFDL 1.3), with the GLUT window replaced by a Win32 window and a WGL context that closes itself after about a second (D67). See ATTRIBUTION.md.
// The Win32 and OpenGL functions are loaded at run time so `zig run main_c.c -lc` needs no import library.
#include <stdio.h>
#include <stdlib.h>
#include <windows.h>

typedef void (WINAPI *Fn)(void);
static HMODULE gl32;
#define GL(name) ((Fn)GetProcAddress(gl32, name))

static void (WINAPI *glClearColor)(float, float, float, float);
static void (WINAPI *glClear)(unsigned);
static void (WINAPI *glShadeModel)(unsigned);
static void (WINAPI *glLoadIdentity)(void);
static void (WINAPI *glTranslatef)(float, float, float);
static void (WINAPI *glBegin)(unsigned);
static void (WINAPI *glEnd)(void);
static void (WINAPI *glColor3f)(float, float, float);
static void (WINAPI *glVertex2f)(float, float);
static void (WINAPI *glFlush)(void);
static void (WINAPI *glViewport)(int, int, int, int);
static void (WINAPI *glMatrixMode)(unsigned);
static void (WINAPI *glOrtho)(double, double, double, double, double, double);
static void (WINAPI *glReadPixels)(int, int, int, int, unsigned, unsigned, void *);
static void (WINAPI *glGetIntegerv)(unsigned, int *);

#define GL_COLOR_BUFFER_BIT 0x4000
#define GL_DEPTH_BUFFER_BIT 0x100
#define GL_SMOOTH 0x1D01
#define GL_TRIANGLES 4
#define GL_PROJECTION 0x1701
#define GL_MODELVIEW 0x1700
#define GL_RGB 0x1907
#define GL_UNSIGNED_BYTE 0x1401
#define GL_VIEWPORT 0x0BA2

void paint(void)
{
  glClearColor(0.2, 0.2, 0.2, 0.0);
  glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT);

  glShadeModel(GL_SMOOTH);

  glLoadIdentity();
  glTranslatef(-15.0, -15.0, 0.0);

  glBegin(GL_TRIANGLES);
  glColor3f(1.0, 0.0, 0.0);
  glVertex2f(0.0, 0.0);
  glColor3f(0.0, 1.0, 0.0);
  glVertex2f(30.0, 0.0);
  glColor3f(0.0, 0.0, 1.0);
  glVertex2f(0.0, 30.0);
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
static void pixel(int x, int y, int rgb[3])
{
  unsigned char p[3];
  glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p);
  rgb[0] = p[0]; rgb[1] = p[1]; rgb[2] = p[2];
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
static const char *name(int rgb[3])
{
  if (rgb[0] > 192 && rgb[1] < 64 && rgb[2] < 64) return "red";
  if (rgb[1] > 192 && rgb[0] < 64 && rgb[2] < 64) return "green";
  if (rgb[2] > 192 && rgb[0] < 64 && rgb[1] < 64) return "blue";
  if (abs(rgb[0] - rgb[1]) <= 4 && abs(rgb[1] - rgb[2]) <= 4 && rgb[0] > 70 && rgb[0] < 100) return "grey";
  return "other";
}

int main(int argc, char *argv[])
{
  HMODULE user32 = LoadLibraryA("user32.dll");
  HMODULE gdi32 = LoadLibraryA("gdi32.dll");
  gl32 = LoadLibraryA("opengl32.dll");
  HINSTANCE (WINAPI *getModule)(LPCWSTR) = (void *)GetProcAddress(GetModuleHandleA("kernel32.dll"), "GetModuleHandleW");
  ATOM (WINAPI *registerClass)(const WNDCLASSW *) = (void *)GetProcAddress(user32, "RegisterClassW");
  BOOL (WINAPI *adjustRect)(RECT *, DWORD, BOOL) = (void *)GetProcAddress(user32, "AdjustWindowRect");
  HWND (WINAPI *createWindow)(DWORD, LPCWSTR, LPCWSTR, DWORD, int, int, int, int, HWND, HMENU, HINSTANCE, LPVOID) = (void *)GetProcAddress(user32, "CreateWindowExW");
  HDC (WINAPI *getDC)(HWND) = (void *)GetProcAddress(user32, "GetDC");
  BOOL (WINAPI *peekMessage)(MSG *, HWND, UINT, UINT, UINT) = (void *)GetProcAddress(user32, "PeekMessageW");
  LRESULT (WINAPI *dispatchMessage)(const MSG *) = (void *)GetProcAddress(user32, "DispatchMessageW");
  int (WINAPI *releaseDC)(HWND, HDC) = (void *)GetProcAddress(user32, "ReleaseDC");
  BOOL (WINAPI *destroyWindow)(HWND) = (void *)GetProcAddress(user32, "DestroyWindow");
  int (WINAPI *choosePixelFormat)(HDC, const PIXELFORMATDESCRIPTOR *) = (void *)GetProcAddress(gdi32, "ChoosePixelFormat");
  BOOL (WINAPI *setPixelFormat)(HDC, int, const PIXELFORMATDESCRIPTOR *) = (void *)GetProcAddress(gdi32, "SetPixelFormat");
  BOOL (WINAPI *swapBuffers)(HDC) = (void *)GetProcAddress(gdi32, "SwapBuffers");
  HGLRC (WINAPI *wglCreateContext)(HDC) = (void *)GL("wglCreateContext");
  BOOL (WINAPI *wglMakeCurrent)(HDC, HGLRC) = (void *)GL("wglMakeCurrent");
  BOOL (WINAPI *wglDeleteContext)(HGLRC) = (void *)GL("wglDeleteContext");
  *(Fn *)&glClearColor = GL("glClearColor"); *(Fn *)&glClear = GL("glClear");
  *(Fn *)&glShadeModel = GL("glShadeModel"); *(Fn *)&glLoadIdentity = GL("glLoadIdentity");
  *(Fn *)&glTranslatef = GL("glTranslatef"); *(Fn *)&glBegin = GL("glBegin");
  *(Fn *)&glEnd = GL("glEnd"); *(Fn *)&glColor3f = GL("glColor3f");
  *(Fn *)&glVertex2f = GL("glVertex2f"); *(Fn *)&glFlush = GL("glFlush");
  *(Fn *)&glViewport = GL("glViewport"); *(Fn *)&glMatrixMode = GL("glMatrixMode");
  *(Fn *)&glOrtho = GL("glOrtho"); *(Fn *)&glReadPixels = GL("glReadPixels");
  *(Fn *)&glGetIntegerv = GL("glGetIntegerv");

  // A window class whose window procedure is the system's default one, so no callback is needed.
  HINSTANCE inst = getModule(NULL);
  WNDCLASSW wc = {0};
  wc.lpfnWndProc = (WNDPROC)GetProcAddress(user32, "DefWindowProcW");
  wc.hInstance = inst;
  wc.lpszClassName = L"GLTriangle";
  registerClass(&wc);
  RECT r = {0, 0, 640, 480};
  adjustRect(&r, WS_OVERLAPPEDWINDOW, FALSE);
  HWND hwnd = createWindow(0, L"GLTriangle", L"Triangle", WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100,
                           r.right - r.left, r.bottom - r.top, NULL, NULL, inst, NULL);
  printf("Window created: Triangle\n");

  HDC hdc = getDC(hwnd);
  PIXELFORMATDESCRIPTOR pfd = {0};
  pfd.nSize = sizeof pfd; pfd.nVersion = 1;
  pfd.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
  pfd.iPixelType = PFD_TYPE_RGBA; pfd.cColorBits = 32; pfd.cDepthBits = 24;
  setPixelFormat(hdc, choosePixelFormat(hdc, &pfd), &pfd);
  HGLRC rc = wglCreateContext(hdc);
  wglMakeCurrent(hdc, rc);
  printf(rc ? "OpenGL context created\n" : "OpenGL context failed\n");

  reshape(640, 480);
  int viewport[4], red[3], green[3], blue[3], centre[3], outside[3];
  for (int frame = 0; frame < 60; frame++) {
    paint();
    if (frame == 0) {
      glGetIntegerv(GL_VIEWPORT, viewport);
      pixel(170, 130, red); pixel(460, 125, green); pixel(165, 340, blue);
      pixel(267, 200, centre); pixel(600, 400, outside);
    }
    swapBuffers(hdc);
    MSG msg;
    while (peekMessage(&msg, NULL, 0, 0, 1)) dispatchMessage(&msg);
    Sleep(16);
  }
  printf("Viewport: %d %d %d %d\n", viewport[0], viewport[1], viewport[2], viewport[3]);
  printf("Pixel near red vertex: %s\n", name(red));
  printf("Pixel near green vertex: %s\n", name(green));
  printf("Pixel near blue vertex: %s\n", name(blue));
  printf("Pixel at centroid: %s\n", name(centre));
  printf("Pixel outside triangle: %d %d %d\n", outside[0], outside[1], outside[2]);

  wglMakeCurrent(NULL, NULL);
  wglDeleteContext(rc);
  releaseDC(hwnd, hdc);
  destroyWindow(hwnd);
  printf("Window closed\n");
  return EXIT_SUCCESS;
}
