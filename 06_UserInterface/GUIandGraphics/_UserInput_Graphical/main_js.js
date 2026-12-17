// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated for this toolchain (D67: Win32 controls through bun:ffi; the RC solution uses the browser's prompt(), which Bun does not have). See ATTRIBUTION.md.
// The RC task (a string and the number 75000) is kept. The program fills the fields itself, reads them back,
// prints what it read and closes the window after about one second.
import { dlopen, FFIType, ptr } from "bun:ffi";

const { CreateWindowExW, SetWindowTextW, GetWindowTextW, ShowWindow, DestroyWindow, PeekMessageW,
        TranslateMessage, DispatchMessageW, MsgWaitForMultipleObjects } = dlopen("user32.dll", {
  CreateWindowExW: { args: ["u32", "ptr", "ptr", "u32", "i32", "i32", "i32", "i32", "ptr", "ptr", "ptr", "ptr"], returns: "ptr" },
  SetWindowTextW: { args: ["ptr", "ptr"], returns: "i32" },
  GetWindowTextW: { args: ["ptr", "ptr", "i32"], returns: "i32" },
  ShowWindow: { args: ["ptr", "i32"], returns: "i32" },
  DestroyWindow: { args: ["ptr"], returns: "i32" },
  PeekMessageW: { args: ["ptr", "ptr", "u32", "u32", "u32"], returns: "i32" },
  TranslateMessage: { args: ["ptr"], returns: "i32" },
  DispatchMessageW: { args: ["ptr"], returns: "ptr" },
  MsgWaitForMultipleObjects: { args: ["u32", "ptr", "i32", "u32", "u32"], returns: "u32" },
}).symbols;

const WS_CHILD = 0x40000000, WS_VISIBLE = 0x10000000, WS_BORDER = 0x00800000, WS_OVERLAPPEDWINDOW = 0x00cf0000;
const ES_AUTOHSCROLL = 0x80, ES_NUMBER = 0x2000;

const wide = (s) => Buffer.from(s + "\0", "utf16le");
const make = (style, cls, text, x, y, w, h, parent) =>
  CreateWindowExW(0, ptr(wide(cls)), ptr(wide(text)), style, x, y, w, h, parent, null, null, null);

const readBack = (h) => {
  const buf = Buffer.alloc(512);
  const n = GetWindowTextW(h, ptr(buf), 256);
  return buf.subarray(0, n * 2).toString("utf16le");
};

const child = WS_CHILD | WS_VISIBLE;
const win = make((WS_OVERLAPPEDWINDOW | WS_VISIBLE) >>> 0, "STATIC", "Insert values", 100, 100, 360, 180, null);
make(child, "STATIC", "Enter a string", 10, 14, 110, 22, win);
const entry = make(child | WS_BORDER | ES_AUTOHSCROLL, "EDIT", "", 130, 10, 200, 24, win);
make(child, "STATIC", "Enter 75000", 10, 50, 110, 22, win);
const spin = make(child | WS_BORDER | ES_NUMBER, "EDIT", "", 130, 46, 200, 24, win);
make(child, "BUTTON", "Ok", 130, 86, 80, 28, win);
console.log("Window created");

// The program fills the controls itself (no human at the keyboard).
SetWindowTextW(entry, ptr(wide("Hello, World")));
SetWindowTextW(spin, ptr(wide("75000")));
ShowWindow(win, 5);

// Keep the window on screen and serviced for about one second.
const msg = Buffer.alloc(64);
const start = Date.now();
while (Date.now() - start < 1000) {
  while (PeekMessageW(ptr(msg), null, 0, 0, 1) !== 0) {
    TranslateMessage(ptr(msg));
    DispatchMessageW(ptr(msg));
  }
  MsgWaitForMultipleObjects(0, null, 0, 20, 0x04ff);
}

// Read the controls back.
console.log("String entered: " + readBack(entry));
console.log("Integer entered: " + parseInt(readBack(spin), 10));

DestroyWindow(win);
console.log("Window closed");
