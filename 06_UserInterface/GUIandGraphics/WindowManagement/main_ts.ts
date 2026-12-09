import { Webview } from "jsr:@webview/webview@0.9.0";
import { join, fromFileUrl, dirname } from "jsr:@std/path@1.1.3";
import { encodeBase64 } from "jsr:@std/encoding@1.0.10/base64";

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
  }
});

const __dirname = dirname(fromFileUrl(import.meta.url));
const htmlPath = join(__dirname, "rsc\\index.html");
const htmlContent = await Deno.readTextFile(htmlPath);

const wv = new Webview();
wv.title = "Universal Window Manager";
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

const b64 = encodeBase64(new TextEncoder().encode(htmlContent));
wv.navigate(`data:text/html;base64,${b64}`);

wv.run();