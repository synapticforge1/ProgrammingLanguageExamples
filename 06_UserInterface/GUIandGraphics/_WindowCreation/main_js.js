// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (Rosetta Code has no JavaScript solution; D67: a real window through the Win32 API with bun:ffi). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { dlopen, FFIType, ptr } from "bun:ffi";

const { CreateWindowExW, GetWindowTextW, PeekMessageW, TranslateMessage, DispatchMessageW, SendMessageW, IsWindow } =
  dlopen("user32.dll", {
    CreateWindowExW: { args: [FFIType.u32, FFIType.ptr, FFIType.ptr, FFIType.u32, FFIType.i32, FFIType.i32, FFIType.i32, FFIType.i32,
                              FFIType.ptr, FFIType.ptr, FFIType.ptr, FFIType.ptr], returns: FFIType.ptr },
    GetWindowTextW: { args: [FFIType.ptr, FFIType.ptr, FFIType.i32], returns: FFIType.i32 },
    PeekMessageW: { args: [FFIType.ptr, FFIType.ptr, FFIType.u32, FFIType.u32, FFIType.u32], returns: FFIType.i32 },
    TranslateMessage: { args: [FFIType.ptr], returns: FFIType.i32 },
    DispatchMessageW: { args: [FFIType.ptr], returns: FFIType.i64 },
    SendMessageW: { args: [FFIType.ptr, FFIType.u32, FFIType.u64, FFIType.i64], returns: FFIType.i64 },
    IsWindow: { args: [FFIType.ptr], returns: FFIType.i32 },
  }).symbols;

const wide = (s) => Buffer.from(s + "\0", "utf16le");

// STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
const WS_OVERLAPPEDWINDOW = 0x00cf0000, WS_VISIBLE = 0x10000000;
const win = CreateWindowExW(0, ptr(wide("STATIC")), ptr(wide("Hello")), WS_OVERLAPPEDWINDOW | WS_VISIBLE,
                            100, 100, 400, 300, null, null, null, null);
if (!win) {
  console.log("Window not created");
} else {
  const title = Buffer.alloc(128);
  const n = GetWindowTextW(win, ptr(title), 64);
  console.log("Window created: " + title.toString("utf16le", 0, n * 2));

  // keep the window open for about a second, handling its messages
  const msg = Buffer.alloc(48);
  const end = Date.now() + 1000;
  while (Date.now() < end) {
    while (PeekMessageW(ptr(msg), null, 0, 0, 1)) { TranslateMessage(ptr(msg)); DispatchMessageW(ptr(msg)); }
    await Bun.sleep(10);
  }

  SendMessageW(win, 0x0010, 0n, 0n); // WM_CLOSE: the request to close
  console.log(IsWindow(win) ? "Window still open" : "Window closed");
}
