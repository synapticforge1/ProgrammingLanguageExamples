// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution); Deno.dlopen calls the Win32 and OpenGL functions, and the window closes itself after about a second (D67). Task text: GFDL 1.3. See ATTRIBUTION.md.
const GL_COLOR_BUFFER_BIT = 0x4000, GL_DEPTH_BUFFER_BIT = 0x100, GL_SMOOTH = 0x1D01, GL_TRIANGLES = 4;
const GL_PROJECTION = 0x1701, GL_MODELVIEW = 0x1700, GL_RGB = 0x1907, GL_UNSIGNED_BYTE = 0x1401, GL_VIEWPORT = 0x0BA2;
const WS_OVERLAPPEDWINDOW = 0xCF0000, WS_VISIBLE = 0x10000000;

const kernel32 = Deno.dlopen("kernel32.dll", {
  GetModuleHandleW: { parameters: ["buffer"], result: "pointer" },
  GetProcAddress: { parameters: ["pointer", "buffer"], result: "pointer" },
});
const user32 = Deno.dlopen("user32.dll", {
  RegisterClassW: { parameters: ["buffer"], result: "u16" },
  AdjustWindowRect: { parameters: ["buffer", "u32", "i32"], result: "i32" },
  CreateWindowExW: {
    parameters: ["u32", "buffer", "buffer", "u32", "i32", "i32", "i32", "i32", "pointer", "pointer", "pointer", "pointer"],
    result: "pointer",
  },
  GetDC: { parameters: ["pointer"], result: "pointer" },
  ReleaseDC: { parameters: ["pointer", "pointer"], result: "i32" },
  DestroyWindow: { parameters: ["pointer"], result: "i32" },
  PeekMessageW: { parameters: ["buffer", "pointer", "u32", "u32", "u32"], result: "i32" },
  DispatchMessageW: { parameters: ["buffer"], result: "isize" },
});
const gdi32 = Deno.dlopen("gdi32.dll", {
  ChoosePixelFormat: { parameters: ["pointer", "buffer"], result: "i32" },
  SetPixelFormat: { parameters: ["pointer", "i32", "buffer"], result: "i32" },
  SwapBuffers: { parameters: ["pointer"], result: "i32" },
});
const gl = Deno.dlopen("opengl32.dll", {
  wglCreateContext: { parameters: ["pointer"], result: "pointer" },
  wglMakeCurrent: { parameters: ["pointer", "pointer"], result: "i32" },
  wglDeleteContext: { parameters: ["pointer"], result: "i32" },
  glClearColor: { parameters: ["f32", "f32", "f32", "f32"], result: "void" },
  glClear: { parameters: ["u32"], result: "void" },
  glShadeModel: { parameters: ["u32"], result: "void" },
  glLoadIdentity: { parameters: [], result: "void" },
  glTranslatef: { parameters: ["f32", "f32", "f32"], result: "void" },
  glBegin: { parameters: ["u32"], result: "void" },
  glEnd: { parameters: [], result: "void" },
  glColor3f: { parameters: ["f32", "f32", "f32"], result: "void" },
  glVertex2f: { parameters: ["f32", "f32"], result: "void" },
  glFlush: { parameters: [], result: "void" },
  glViewport: { parameters: ["i32", "i32", "i32", "i32"], result: "void" },
  glMatrixMode: { parameters: ["u32"], result: "void" },
  glOrtho: { parameters: ["f64", "f64", "f64", "f64", "f64", "f64"], result: "void" },
  glReadPixels: { parameters: ["i32", "i32", "i32", "i32", "u32", "u32", "buffer"], result: "void" },
  glGetIntegerv: { parameters: ["u32", "buffer"], result: "void" },
});
const { glClearColor, glClear, glShadeModel, glLoadIdentity, glTranslatef, glBegin, glEnd, glColor3f, glVertex2f,
  glFlush, glViewport, glMatrixMode, glOrtho, glReadPixels, glGetIntegerv } = gl.symbols;

function paint(): void {
  glClearColor(0.2, 0.2, 0.2, 0.0);
  glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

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

function reshape(width: number, height: number): void {
  glViewport(0, 0, width, height);
  glMatrixMode(GL_PROJECTION);
  glLoadIdentity();
  glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
  glMatrixMode(GL_MODELVIEW);
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
function pixel(x: number, y: number): number[] {
  const p = new Uint8Array(4);
  glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p);
  return [p[0], p[1], p[2]];
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
function name([r, g, b]: number[]): string {
  if (r > 192 && g < 64 && b < 64) return "red";
  if (g > 192 && r < 64 && b < 64) return "green";
  if (b > 192 && r < 64 && g < 64) return "blue";
  if (Math.abs(r - g) <= 4 && Math.abs(g - b) <= 4 && r > 70 && r < 100) return "grey";
  return "other";
}

function wide(s: string): Uint16Array {
  const u = new Uint16Array(s.length + 1);
  for (let i = 0; i < s.length; i++) u[i] = s.charCodeAt(i);
  return u;
}

const inst = kernel32.symbols.GetModuleHandleW(null as unknown as Uint8Array);
// A window class whose window procedure is the system's default one, so no callback is needed.
const user32Handle = kernel32.symbols.GetModuleHandleW(wide("user32.dll"));
const defWindowProc = kernel32.symbols.GetProcAddress(user32Handle, new TextEncoder().encode("DefWindowProcW\0"));
const cls = wide("GLTriangle");
const wc = new DataView(new ArrayBuffer(72));
wc.setBigUint64(8, BigInt(Deno.UnsafePointer.value(defWindowProc)), true);
wc.setBigUint64(24, BigInt(Deno.UnsafePointer.value(inst)), true);
wc.setBigUint64(64, BigInt(Deno.UnsafePointer.value(Deno.UnsafePointer.of(cls))), true);
user32.symbols.RegisterClassW(new Uint8Array(wc.buffer));
const rect = new Int32Array([0, 0, 640, 480]);
user32.symbols.AdjustWindowRect(rect, WS_OVERLAPPEDWINDOW, 0);
const hwnd = user32.symbols.CreateWindowExW(0, cls, wide("Triangle"), WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100,
  rect[2] - rect[0], rect[3] - rect[1], null, null, inst, null);
console.log("Window created: Triangle");

const hdc = user32.symbols.GetDC(hwnd);
const pfd = new DataView(new ArrayBuffer(40));
pfd.setUint16(0, 40, true);
pfd.setUint16(2, 1, true);
pfd.setUint32(4, 0x4 | 0x20 | 0x1, true); // draw to window, support OpenGL, double buffer
pfd.setUint8(9, 32); // cColorBits
pfd.setUint8(23, 24); // cDepthBits
const pfdBytes = new Uint8Array(pfd.buffer);
gdi32.symbols.SetPixelFormat(hdc, gdi32.symbols.ChoosePixelFormat(hdc, pfdBytes), pfdBytes);
const rc = gl.symbols.wglCreateContext(hdc);
gl.symbols.wglMakeCurrent(hdc, rc);
console.log(rc !== null ? "OpenGL context created" : "OpenGL context failed");

reshape(640, 480);
const viewport = new Int32Array(4);
const points = [[170, 130], [460, 125], [165, 340], [267, 200], [600, 400]];
let colours: number[][] = [];
const msg = new Uint8Array(48);
for (let frame = 0; frame < 60; frame++) {
  paint();
  if (frame === 0) {
    glGetIntegerv(GL_VIEWPORT, viewport);
    colours = points.map(([x, y]) => pixel(x, y));
  }
  gdi32.symbols.SwapBuffers(hdc);
  while (user32.symbols.PeekMessageW(msg, null, 0, 0, 1) !== 0) user32.symbols.DispatchMessageW(msg);
  await new Promise((resolve) => setTimeout(resolve, 16));
}
console.log(`Viewport: ${viewport[0]} ${viewport[1]} ${viewport[2]} ${viewport[3]}`);
console.log(`Pixel near red vertex: ${name(colours[0])}`);
console.log(`Pixel near green vertex: ${name(colours[1])}`);
console.log(`Pixel near blue vertex: ${name(colours[2])}`);
console.log(`Pixel at centroid: ${name(colours[3])}`);
console.log(`Pixel outside triangle: ${colours[4][0]} ${colours[4][1]} ${colours[4][2]}`);

gl.symbols.wglMakeCurrent(null, null);
gl.symbols.wglDeleteContext(rc);
user32.symbols.ReleaseDC(hwnd, hdc);
user32.symbols.DestroyWindow(hwnd);
console.log("Window closed");
