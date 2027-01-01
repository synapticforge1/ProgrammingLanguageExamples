// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): after 0.5 s the window is hidden, shown, minimized, restored, maximized, restored, moved and resized through user32, each step printed from a read-back, and it closes itself after a second (process.exit(0) at the end, because the bound callbacks kept the process alive).
// Changed (D92): runs in Bun, with the npm package webview-bun and Node's standard library.
import { dlopen } from "bun:ffi";
import { Buffer } from "node:buffer";
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import process from "node:process";
import { fileURLToPath } from "node:url";
import { Webview } from "webview-bun";
import { lib } from "webview-bun/src/ffi.ts";

// Windows API Constants
const SW_MINIMIZE = 6;
const SW_MAXIMIZE = 3;
const SW_RESTORE = 9; // Added to return to normal size

// Load user32.dll with the addition of IsZoomed
const user32 = dlopen("user32.dll", {
  "ShowWindow": {
    args: ["ptr", "i32"],
    returns: "bool",
  },
  "GetActiveWindow": {
    args: [],
    returns: "ptr",
  },
  "IsZoomed": { // Checks if the window is maximized
    args: ["ptr"],
    returns: "bool",
  },
  "IsIconic": { args: ["ptr"], returns: "bool" },
  "IsWindowVisible": { args: ["ptr"], returns: "bool" },
  "IsWindow": { args: ["ptr"], returns: "bool" },
  "MoveWindow": { args: ["ptr", "i32", "i32", "i32", "i32", "bool"], returns: "bool" },
  "GetWindowRect": { args: ["ptr", "ptr"], returns: "bool" },
});

const __dirname = dirname(fileURLToPath(import.meta.url));
const htmlPath = join(__dirname, "rsc", "index.html");
const htmlContent = await readFile(htmlPath, "utf8");

const wv = new Webview();
// Ends wv.run(), which then destroys the window. wv.destroy() here would free this callback while it is still running.
const closeWindow = () => lib.symbols.webview_terminate(wv.unsafeHandle);
const title = "Universal Window Manager";
wv.title = title;
wv.size = { width: 800, height: 600, hint: 0 };

// UPDATED BINDING: Now toggles like Python
wv.bind("uiMaximize", () => {
    const hwnd = user32.symbols.GetActiveWindow();
    
    // Check if window is already maximized
    const isMaximized = user32.symbols.IsZoomed(hwnd);
    
    if (isMaximized) {
        // If maximized, restore to normal size
        user32.symbols.ShowWindow(hwnd, SW_RESTORE);
    } else {
        // Otherwise, maximize it
        user32.symbols.ShowWindow(hwnd, SW_MAXIMIZE);
    }
});

wv.bind("uiMinimize", () => {
    const hwnd = user32.symbols.GetActiveWindow();
    user32.symbols.ShowWindow(hwnd, SW_MINIMIZE);
});

wv.bind("uiTerminate", closeWindow);

// D67: run the window actions for real, print what was read back, then close after a second.
const hwnd = wv.unsafeWindowHandle;
const tf = (b: boolean) => (b ? "true" : "false");
const rect = new Int32Array(4);
wv.bind("uiSelfTest", () => {
    console.log(`Window created: ${title}`);

    user32.symbols.ShowWindow(hwnd, 0); // SW_HIDE
    console.log(`Window hidden: visible=${tf(user32.symbols.IsWindowVisible(hwnd))}`);

    user32.symbols.ShowWindow(hwnd, 5); // SW_SHOW
    console.log(`Window shown: visible=${tf(user32.symbols.IsWindowVisible(hwnd))}`);

    user32.symbols.ShowWindow(hwnd, SW_MINIMIZE);
    console.log(`Window minimized: minimized=${tf(user32.symbols.IsIconic(hwnd))}`);

    user32.symbols.ShowWindow(hwnd, SW_RESTORE);
    console.log(`Window restored: minimized=${tf(user32.symbols.IsIconic(hwnd))} maximized=${tf(user32.symbols.IsZoomed(hwnd))}`);

    user32.symbols.ShowWindow(hwnd, SW_MAXIMIZE);
    console.log(`Window maximized: maximized=${tf(user32.symbols.IsZoomed(hwnd))}`);

    user32.symbols.ShowWindow(hwnd, SW_RESTORE);
    console.log(`Window restored: minimized=${tf(user32.symbols.IsIconic(hwnd))} maximized=${tf(user32.symbols.IsZoomed(hwnd))}`);

    user32.symbols.MoveWindow(hwnd, 100, 80, 400, 300, true);
    user32.symbols.GetWindowRect(hwnd, rect);
    console.log(`Window moved: x=${rect[0]} y=${rect[1]}`);

    user32.symbols.MoveWindow(hwnd, 100, 80, 640, 480, true);
    user32.symbols.GetWindowRect(hwnd, rect);
    console.log(`Window resized: width=${rect[2] - rect[0]} height=${rect[3] - rect[1]}`);

});
// Timers do not run while wv.run() blocks, so the waits are in the page: self-test after 0.5 s, close 1 s later.
wv.init("setTimeout(async () => { try { await window.uiSelfTest(); } finally { setTimeout(() => window.uiTerminate(), 1000); } }, 500);");

const b64 = Buffer.from(htmlContent).toString("base64");
wv.navigate(`data:text/html;base64,${b64}`);

wv.run();
console.log(`Window closed: exists=${tf(user32.symbols.IsWindow(hwnd))}`);
process.exit(0); // do not wait for anything the window left behind
