// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): after 0.5 s the window is hidden, shown, minimized, restored, maximized, restored, moved and resized through user32, each step printed from a read-back, and it closes itself after a second (process.exit(0) at the end, because the bound callbacks kept the process alive).
// Changed (D92): Node's standard library replaces Deno's.
import { Webview } from "jsr:@webview/webview@0.9.0";
import { Buffer } from "node:buffer";
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import process from "node:process";
import { fileURLToPath } from "node:url";

// Windows API Constants
const SW_MINIMIZE = 6;
const SW_MAXIMIZE = 3;
const SW_RESTORE = 9; // Added to return to normal size

// Load user32.dll with the addition of IsZoomed
const user32 = Deno.dlopen("user32.dll", {
  "ShowWindow": {
    parameters: ["pointer", "i32"],
    result: "bool",
  },
  "GetActiveWindow": {
    parameters: [],
    result: "pointer",
  },
  "IsZoomed": { // Checks if the window is maximized
    parameters: ["pointer"],
    result: "bool",
  },
  "IsIconic": { parameters: ["pointer"], result: "bool" },
  "IsWindowVisible": { parameters: ["pointer"], result: "bool" },
  "IsWindow": { parameters: ["pointer"], result: "bool" },
  "MoveWindow": { parameters: ["pointer", "i32", "i32", "i32", "i32", "bool"], result: "bool" },
  "GetWindowRect": { parameters: ["pointer", "buffer"], result: "bool" },
});

const __dirname = dirname(fileURLToPath(import.meta.url));
const htmlPath = join(__dirname, "rsc\\index.html");
const htmlContent = await readFile(htmlPath, "utf8");

const wv = new Webview();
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

wv.bind("uiTerminate", () => {
    wv.destroy();
});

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
// Deno timers do not run while wv.run() blocks, so the waits are in the page: self-test after 0.5 s, close 1 s later.
wv.init("setTimeout(async () => { try { await window.uiSelfTest(); } finally { setTimeout(() => window.uiTerminate(), 1000); } }, 500);");

const b64 = Buffer.from(htmlContent).toString("base64");
wv.navigate(`data:text/html;base64,${b64}`);

wv.run();
console.log(`Window closed: exists=${tf(user32.symbols.IsWindow(hwnd))}`);
process.exit(0); // the bound callbacks keep Deno alive after the window is gone
