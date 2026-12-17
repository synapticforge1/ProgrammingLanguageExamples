// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through bun:ffi; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { dlopen, FFIType, ptr } from "bun:ffi";

const { CreateWindowExW, CreateMenu, CreatePopupMenu, AppendMenuW, SetMenu, GetMenuItemCount, GetMenuStringW,
        ShowWindow, PostMessageW, PeekMessageW, DestroyWindow, IsWindow } = dlopen("user32.dll", {
  CreateWindowExW: { args: ["u32", "ptr", "ptr", "u32", "i32", "i32", "i32", "i32", "ptr", "ptr", "ptr", "ptr"], returns: "ptr" },
  CreateMenu: { args: [], returns: "ptr" },
  CreatePopupMenu: { args: [], returns: "ptr" },
  AppendMenuW: { args: ["ptr", "u32", "u64", "ptr"], returns: "i32" },
  SetMenu: { args: ["ptr", "ptr"], returns: "i32" },
  GetMenuItemCount: { args: ["ptr"], returns: "i32" },
  GetMenuStringW: { args: ["ptr", "u32", "ptr", "i32", "u32"], returns: "i32" },
  ShowWindow: { args: ["ptr", "i32"], returns: "i32" },
  PostMessageW: { args: ["ptr", "u32", "u64", "i64"], returns: "i32" },
  PeekMessageW: { args: ["ptr", "ptr", "u32", "u32", "u32"], returns: "i32" },
  DestroyWindow: { args: ["ptr"], returns: "i32" },
  IsWindow: { args: ["ptr"], returns: "i32" },
}).symbols;
const { Sleep } = dlopen("kernel32.dll", { Sleep: { args: ["u32"], returns: "void" } }).symbols;

const wide = (s) => Buffer.from(s + "\0", "utf16le");
function menuString(popup, id) {
  const buf = Buffer.alloc(128);
  const n = GetMenuStringW(popup, id, ptr(buf), 64, 0);
  return buf.toString("utf16le", 0, n * 2);
}

const labels = ["1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit"];
const hwnd = CreateWindowExW(0, ptr(wide("STATIC")), ptr(wide("M E N U")), 0x10CF0000, 100, 100, 500, 450, null, null, null, null);
const bar = CreateMenu();
const popup = CreatePopupMenu();
labels.forEach((l, i) => AppendMenuW(popup, 0, BigInt(i + 1), ptr(wide(l))));
AppendMenuW(bar, 0x10, BigInt(popup), ptr(wide("M E N U")));
SetMenu(hwnd, bar);
ShowWindow(hwnd, 5);
console.log("Window created: M E N U");

console.log(`Menu items: ${GetMenuItemCount(popup)}`);
for (let i = 1; i <= 5; i++) console.log(menuString(popup, i));

// choose item 3 as the user would: the menu sends WM_COMMAND with the item id
PostMessageW(hwnd, 0x0111, 3n, 0n);
const msg = Buffer.alloc(48);
while (true) {
  if (PeekMessageW(ptr(msg), null, 0, 0, 1) !== 0 && msg.readUInt32LE(8) === 0x0111) break;
}
const id = Number(msg.readBigUInt64LE(16));
const text = menuString(popup, id);
console.log(`Menu item invoked: ${id}`);
console.log(`You chose : ${text.slice(3)}`);

Sleep(1000);
DestroyWindow(hwnd);
console.log(IsWindow(hwnd) !== 0 ? "Window open" : "Window closed");
