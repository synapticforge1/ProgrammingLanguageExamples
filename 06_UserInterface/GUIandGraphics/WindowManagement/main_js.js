// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through bun:ffi; D67: the window closes itself after a second.
import { dlopen, FFIType, JSCallback, ptr } from "bun:ffi";

const { i32, u32, ptr: p, u16, void: v } = FFIType;
const user32 = dlopen("user32.dll", {
  RegisterClassExW: { args: [p], returns: u16 },
  CreateWindowExW: { args: [u32, p, p, u32, i32, i32, i32, i32, p, p, p, p], returns: p },
  DefWindowProcW: { args: [p, u32, p, p], returns: p },
  DestroyWindow: { args: [p], returns: i32 },
  PostQuitMessage: { args: [i32], returns: v },
  ShowWindow: { args: [p, i32], returns: i32 },
  UpdateWindow: { args: [p], returns: i32 },
  MoveWindow: { args: [p, i32, i32, i32, i32, i32], returns: i32 },
  GetWindowRect: { args: [p, p], returns: i32 },
  IsWindowVisible: { args: [p], returns: i32 },
  IsIconic: { args: [p], returns: i32 },
  IsZoomed: { args: [p], returns: i32 },
  IsWindow: { args: [p], returns: i32 },
  SendMessageW: { args: [p, u32, p, p], returns: p },
  PeekMessageW: { args: [p, p, u32, u32, u32], returns: i32 },
  TranslateMessage: { args: [p], returns: i32 },
  DispatchMessageW: { args: [p], returns: p },
}).symbols;
const kernel32 = dlopen("kernel32.dll", { GetModuleHandleW: { args: [p], returns: p } }).symbols;

const WM_DESTROY = 0x0002, WM_CLOSE = 0x0010, WS_OVERLAPPEDWINDOW = 0x00cf0000;
const SW_HIDE = 0, SW_MAXIMIZE = 3, SW_SHOW = 5, SW_MINIMIZE = 6, SW_RESTORE = 9;

const wide = (s) => Buffer.from(s + "\0", "utf16le");

const wndProc = new JSCallback(
  (hwnd, msg, wParam, lParam) => {
    if (msg === WM_CLOSE) { user32.DestroyWindow(hwnd); return 0; }
    if (msg === WM_DESTROY) { user32.PostQuitMessage(0); return 0; }
    return user32.DefWindowProcW(hwnd, msg, wParam, lParam);
  },
  { args: [p, u32, p, p], returns: p },
);

const className = wide("weirdWindow");
const title = wide("Universal Window Manager");
const hInstance = kernel32.GetModuleHandleW(null);

// WNDCLASSEXW (x64 layout, 80 bytes)
const wc = new DataView(new ArrayBuffer(80));
const wcBuf = new Uint8Array(wc.buffer);
wc.setUint32(0, 80, true);
wc.setBigUint64(8, BigInt(wndProc.ptr), true);
wc.setBigUint64(24, BigInt(hInstance), true);
wc.setBigUint64(48, 6n, true); // COLOR_WINDOW + 1
wc.setBigUint64(64, BigInt(ptr(className)), true);

if (!user32.RegisterClassExW(ptr(wcBuf))) {
  console.log("Window registration failed");
  process.exit(0);
}
const hwnd = user32.CreateWindowExW(0, ptr(className), ptr(title), WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, null, null, hInstance, null);
if (!hwnd) {
  console.log("Window creation failed");
  process.exit(0);
}

const msgBuf = new Uint8Array(48);
const pump = () => {
  while (user32.PeekMessageW(ptr(msgBuf), null, 0, 0, 1)) {
    user32.TranslateMessage(ptr(msgBuf));
    user32.DispatchMessageW(ptr(msgBuf));
  }
};
const tf = (n) => (n ? "true" : "false");

user32.ShowWindow(hwnd, SW_SHOW);
user32.UpdateWindow(hwnd);
pump();
console.log("Window created: Universal Window Manager");

user32.ShowWindow(hwnd, SW_HIDE);
console.log(`Window hidden: visible=${tf(user32.IsWindowVisible(hwnd))}`);

user32.ShowWindow(hwnd, SW_SHOW);
console.log(`Window shown: visible=${tf(user32.IsWindowVisible(hwnd))}`);

user32.ShowWindow(hwnd, SW_MINIMIZE);
console.log(`Window minimized: minimized=${tf(user32.IsIconic(hwnd))}`);

user32.ShowWindow(hwnd, SW_RESTORE);
console.log(`Window restored: minimized=${tf(user32.IsIconic(hwnd))} maximized=${tf(user32.IsZoomed(hwnd))}`);

user32.ShowWindow(hwnd, SW_MAXIMIZE);
console.log(`Window maximized: maximized=${tf(user32.IsZoomed(hwnd))}`);

user32.ShowWindow(hwnd, SW_RESTORE);
console.log(`Window restored: minimized=${tf(user32.IsIconic(hwnd))} maximized=${tf(user32.IsZoomed(hwnd))}`);

const rectBuf = new Int32Array(4);
user32.MoveWindow(hwnd, 100, 80, 400, 300, 1);
user32.GetWindowRect(hwnd, ptr(rectBuf));
console.log(`Window moved: x=${rectBuf[0]} y=${rectBuf[1]}`);

user32.MoveWindow(hwnd, 100, 80, 640, 480, 1);
user32.GetWindowRect(hwnd, ptr(rectBuf));
console.log(`Window resized: width=${rectBuf[2] - rectBuf[0]} height=${rectBuf[3] - rectBuf[1]}`);

pump();
await Bun.sleep(1000);

user32.SendMessageW(hwnd, WM_CLOSE, null, null);
pump();
console.log(`Window closed: exists=${tf(user32.IsWindow(hwnd))}`);
wndProc.close();
