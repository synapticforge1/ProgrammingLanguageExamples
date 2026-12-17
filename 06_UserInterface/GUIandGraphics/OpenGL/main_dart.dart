// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:ffi';
import 'dart:io';

const glColorBufferBit = 0x4000, glDepthBufferBit = 0x100, glSmooth = 0x1D01, glTriangles = 4;
const glProjection = 0x1701, glModelview = 0x1700, glRgb = 0x1907, glUnsignedByte = 0x1401, glViewportId = 0x0BA2;
const wsOverlappedWindow = 0xCF0000, wsVisible = 0x10000000;

final user32 = DynamicLibrary.open('user32.dll');
final gdi32 = DynamicLibrary.open('gdi32.dll');
final kernel32 = DynamicLibrary.open('kernel32.dll');
final gl32 = DynamicLibrary.open('opengl32.dll');

// Memory for structs comes from the C runtime's malloc (dart:ffi has no allocator without package:ffi).
final malloc = DynamicLibrary.open('msvcrt.dll').lookupFunction<Pointer<Uint8> Function(IntPtr), Pointer<Uint8> Function(int)>('malloc');
Pointer<Uint8> alloc(int n) {
  final p = malloc(n);
  for (var i = 0; i < n; i++) {
    p[i] = 0;
  }
  return p;
}

final getModuleHandle = kernel32.lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('GetModuleHandleW');
final defWindowProc = user32.lookup<Void>('DefWindowProcW');
final registerClass = user32.lookupFunction<Uint16 Function(Pointer<Void>), int Function(Pointer<Void>)>('RegisterClassW');
final adjustRect = user32.lookupFunction<Int32 Function(Pointer<Void>, Uint32, Int32), int Function(Pointer<Void>, int, int)>('AdjustWindowRect');
final createWindow = user32.lookupFunction<
    Pointer<Void> Function(Uint32, Pointer<Void>, Pointer<Void>, Uint32, Int32, Int32, Int32, Int32, Pointer<Void>, Pointer<Void>, Pointer<Void>, Pointer<Void>),
    Pointer<Void> Function(int, Pointer<Void>, Pointer<Void>, int, int, int, int, int, Pointer<Void>, Pointer<Void>, Pointer<Void>, Pointer<Void>)>('CreateWindowExW');
final getDC = user32.lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('GetDC');
final releaseDC = user32.lookupFunction<Int32 Function(Pointer<Void>, Pointer<Void>), int Function(Pointer<Void>, Pointer<Void>)>('ReleaseDC');
final destroyWindow = user32.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('DestroyWindow');
final peekMessage = user32.lookupFunction<Int32 Function(Pointer<Void>, Pointer<Void>, Uint32, Uint32, Uint32), int Function(Pointer<Void>, Pointer<Void>, int, int, int)>('PeekMessageW');
final dispatchMessage = user32.lookupFunction<IntPtr Function(Pointer<Void>), int Function(Pointer<Void>)>('DispatchMessageW');
final choosePixelFormat = gdi32.lookupFunction<Int32 Function(Pointer<Void>, Pointer<Void>), int Function(Pointer<Void>, Pointer<Void>)>('ChoosePixelFormat');
final setPixelFormat = gdi32.lookupFunction<Int32 Function(Pointer<Void>, Int32, Pointer<Void>), int Function(Pointer<Void>, int, Pointer<Void>)>('SetPixelFormat');
final swapBuffers = gdi32.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('SwapBuffers');
final wglCreateContext = gl32.lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('wglCreateContext');
final wglMakeCurrent = gl32.lookupFunction<Int32 Function(Pointer<Void>, Pointer<Void>), int Function(Pointer<Void>, Pointer<Void>)>('wglMakeCurrent');
final wglDeleteContext = gl32.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('wglDeleteContext');
final glClearColor = gl32.lookupFunction<Void Function(Float, Float, Float, Float), void Function(double, double, double, double)>('glClearColor');
final glClear = gl32.lookupFunction<Void Function(Uint32), void Function(int)>('glClear');
final glShadeModel = gl32.lookupFunction<Void Function(Uint32), void Function(int)>('glShadeModel');
final glLoadIdentity = gl32.lookupFunction<Void Function(), void Function()>('glLoadIdentity');
final glTranslatef = gl32.lookupFunction<Void Function(Float, Float, Float), void Function(double, double, double)>('glTranslatef');
final glBegin = gl32.lookupFunction<Void Function(Uint32), void Function(int)>('glBegin');
final glEnd = gl32.lookupFunction<Void Function(), void Function()>('glEnd');
final glColor3f = gl32.lookupFunction<Void Function(Float, Float, Float), void Function(double, double, double)>('glColor3f');
final glVertex2f = gl32.lookupFunction<Void Function(Float, Float), void Function(double, double)>('glVertex2f');
final glFlush = gl32.lookupFunction<Void Function(), void Function()>('glFlush');
final glViewport = gl32.lookupFunction<Void Function(Int32, Int32, Int32, Int32), void Function(int, int, int, int)>('glViewport');
final glMatrixMode = gl32.lookupFunction<Void Function(Uint32), void Function(int)>('glMatrixMode');
final glOrtho = gl32.lookupFunction<Void Function(Double, Double, Double, Double, Double, Double), void Function(double, double, double, double, double, double)>('glOrtho');
final glReadPixels = gl32.lookupFunction<Void Function(Int32, Int32, Int32, Int32, Uint32, Uint32, Pointer<Void>), void Function(int, int, int, int, int, int, Pointer<Void>)>('glReadPixels');
final glGetIntegerv = gl32.lookupFunction<Void Function(Uint32, Pointer<Void>), void Function(int, Pointer<Void>)>('glGetIntegerv');

void paint() {
  glClearColor(0.2, 0.2, 0.2, 0.0);
  glClear(glColorBufferBit | glDepthBufferBit);

  glShadeModel(glSmooth);

  glLoadIdentity();
  glTranslatef(-15.0, -15.0, 0.0);

  glBegin(glTriangles);
  glColor3f(1.0, 0.0, 0.0);
  glVertex2f(0.0, 0.0);
  glColor3f(0.0, 1.0, 0.0);
  glVertex2f(30.0, 0.0);
  glColor3f(0.0, 0.0, 1.0);
  glVertex2f(0.0, 30.0);
  glEnd();

  glFlush();
}

void reshape(int width, int height) {
  glViewport(0, 0, width, height);
  glMatrixMode(glProjection);
  glLoadIdentity();
  glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
  glMatrixMode(glModelview);
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
List<int> pixel(int x, int y) {
  final p = alloc(4);
  glReadPixels(x, y, 1, 1, glRgb, glUnsignedByte, p.cast<Void>());
  return [p[0], p[1], p[2]];
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
String name(List<int> c) {
  final r = c[0], g = c[1], b = c[2];
  if (r > 192 && g < 64 && b < 64) return 'red';
  if (g > 192 && r < 64 && b < 64) return 'green';
  if (b > 192 && r < 64 && g < 64) return 'blue';
  if ((r - g).abs() <= 4 && (g - b).abs() <= 4 && r > 70 && r < 100) return 'grey';
  return 'other';
}

Pointer<Void> wide(String s) {
  final p = alloc((s.length + 1) * 2);
  for (var i = 0; i < s.length; i++) {
    p[i * 2] = s.codeUnitAt(i);
  }
  return p.cast<Void>();
}

void main() {
  // A window class whose window procedure is the system's default one, so no callback is needed.
  final inst = getModuleHandle(nullptr);
  final cls = wide('GLTriangle');
  final wc = alloc(72);
  wc.cast<Uint64>()[1] = defWindowProc.address; // lpfnWndProc at offset 8
  wc.cast<Uint64>()[3] = inst.address; // hInstance at offset 24
  wc.cast<Uint64>()[8] = cls.address; // lpszClassName at offset 64
  registerClass(wc.cast<Void>());
  final r = alloc(16).cast<Int32>();
  r[2] = 640;
  r[3] = 480;
  adjustRect(r.cast<Void>(), wsOverlappedWindow, 0);
  final hwnd = createWindow(0, cls, wide('Triangle'), wsOverlappedWindow | wsVisible, 100, 100, r[2] - r[0], r[3] - r[1], nullptr, nullptr, inst, nullptr);
  print('Window created: Triangle');

  final hdc = getDC(hwnd);
  final pfd = alloc(40);
  pfd.cast<Uint16>()[0] = 40;
  pfd.cast<Uint16>()[1] = 1;
  pfd.cast<Uint32>()[1] = 0x4 | 0x20 | 0x1; // draw to window, support OpenGL, double buffer
  pfd[9] = 32; // cColorBits
  pfd[23] = 24; // cDepthBits
  setPixelFormat(hdc, choosePixelFormat(hdc, pfd.cast<Void>()), pfd.cast<Void>());
  final rc = wglCreateContext(hdc);
  wglMakeCurrent(hdc, rc);
  print(rc != nullptr ? 'OpenGL context created' : 'OpenGL context failed');

  reshape(640, 480);
  final viewport = alloc(16).cast<Int32>();
  var red = <int>[], green = <int>[], blue = <int>[], centre = <int>[], outside = <int>[];
  final msg = alloc(48).cast<Void>();
  for (var frame = 0; frame < 60; frame++) {
    paint();
    if (frame == 0) {
      glGetIntegerv(glViewportId, viewport.cast<Void>());
      red = pixel(170, 130);
      green = pixel(460, 125);
      blue = pixel(165, 340);
      centre = pixel(267, 200);
      outside = pixel(600, 400);
    }
    swapBuffers(hdc);
    while (peekMessage(msg, nullptr, 0, 0, 1) != 0) {
      dispatchMessage(msg);
    }
    sleep(const Duration(milliseconds: 16));
  }
  print('Viewport: ${viewport[0]} ${viewport[1]} ${viewport[2]} ${viewport[3]}');
  print('Pixel near red vertex: ${name(red)}');
  print('Pixel near green vertex: ${name(green)}');
  print('Pixel near blue vertex: ${name(blue)}');
  print('Pixel at centroid: ${name(centre)}');
  print('Pixel outside triangle: ${outside[0]} ${outside[1]} ${outside[2]}');

  wglMakeCurrent(nullptr, nullptr);
  wglDeleteContext(rc);
  releaseDC(hwnd, hdc);
  destroyWindow(hwnd);
  print('Window closed');
}
