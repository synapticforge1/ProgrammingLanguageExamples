// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): runs in Bun, with the npm package webview-bun and Node's standard library.
// Changed (D100): runs on every system: it calls the functions of window.cc, which verify.ts builds into the webview library (it called
// user32.dll). The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
import { dlopen } from "bun:ffi";
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import process from "node:process";
import { fileURLToPath } from "node:url";
import { Webview } from "webview-bun";
import { lib } from "webview-bun/src/ffi.ts";

const ask = { args: ["ptr"], returns: "i32" } as const;
const act = { args: ["ptr"], returns: "void" } as const;
const place = { args: ["ptr", "i32", "i32"], returns: "void" } as const;
// verify.ts gives the path of the library it built; otherwise the system looks for it by name.
const names: Record<string, string> = { win32: "webview.dll", darwin: "libwebview.dylib" };
const { symbols: native } = dlopen(process.env.EXAMPLE_LIBRARY ?? names[process.platform] ?? "libwebview.so", {
  window_visible: ask, window_minimized: ask, window_maximized: ask, window_exists: ask,
  window_x: ask, window_y: ask, window_width: ask, window_height: ask,
  window_hide: act, window_show: act, window_minimize: act, window_maximize: act, window_restore: act,
  window_move: place, window_resize: place,
});

const title = "Universal Window Manager";
const html = await readFile(join(dirname(fileURLToPath(import.meta.url)), "rsc", "index.html"), "utf8");
const wv = new Webview();
const handle = wv.unsafeWindowHandle;
wv.title = title;
wv.size = { width: 800, height: 600, hint: 0 };

// Does each thing once and prints what the system then reports.
wv.bind("runSteps", () => {
  native.window_hide(handle);
  console.log(`Window hidden: visible=${native.window_visible(handle) !== 0}`);
  native.window_show(handle);
  console.log(`Window shown: visible=${native.window_visible(handle) !== 0}`);
  native.window_minimize(handle);
  console.log(`Window minimized: minimized=${native.window_minimized(handle) !== 0}`);
  native.window_restore(handle);
  console.log(`Window restored: minimized=${native.window_minimized(handle) !== 0} maximized=${native.window_maximized(handle) !== 0}`);
  native.window_maximize(handle);
  console.log(`Window maximized: maximized=${native.window_maximized(handle) !== 0}`);
  native.window_restore(handle);
  console.log(`Window restored: minimized=${native.window_minimized(handle) !== 0} maximized=${native.window_maximized(handle) !== 0}`);
  native.window_move(handle, 100, 80);
  console.log(`Window moved: x=${native.window_x(handle)} y=${native.window_y(handle)}`);
  native.window_resize(handle, 640, 480);
  console.log(`Window resized: width=${native.window_width(handle)} height=${native.window_height(handle)}`);
  wv.eval("setTimeout(uiTerminate, 1000)");
});

// The three buttons of the page.
wv.bind("uiMaximize", () => {
  if (native.window_maximized(handle) !== 0) native.window_restore(handle);
  else native.window_maximize(handle);
});
wv.bind("uiMinimize", () => native.window_minimize(handle));
// Ends wv.run(), which then destroys the window. wv.destroy() here would free this callback while it is still running.
wv.bind("uiTerminate", () => lib.symbols.webview_terminate(wv.unsafeHandle));

wv.init("window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
wv.setHTML(html);
console.log(`Window created: ${title}`);
wv.run(); // until uiTerminate ends it
console.log(`Window closed: exists=${native.window_exists(handle) !== 0}`);
process.exit(0); // do not wait for anything the window left behind
