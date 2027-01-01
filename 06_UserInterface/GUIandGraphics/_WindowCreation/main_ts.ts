// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): the title is "Hello", the window closes itself after about one second (a page timer calls a bound function that destroys the webview) and the program prints the check lines.
// Changed (D92): runs in Bun, with the npm package webview-bun and Node's standard library.
// Changed (D100): the page calls closeWindow with its heading, which the program prints. webview-bun brings the same webview library that the other languages use.
import { Buffer } from "node:buffer";
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Webview } from "webview-bun";
import { lib } from "webview-bun/src/ffi.ts";

const __dirname = dirname(fileURLToPath(import.meta.url));
const htmlPath = join(__dirname, "rsc", "index.html");
const htmlContent = await readFile(htmlPath, "utf8");

const wv = new Webview();
// Ends wv.run(), which then destroys the window. wv.destroy() here would free this callback while it is still running.
const closeWindow = (heading: string) => {
    console.log(`The page shows: ${heading}`);
    lib.symbols.webview_terminate(wv.unsafeHandle);
};
wv.title = "Hello";
wv.size = { width: 800, height: 600, hint: 0 };
wv.bind("closeWindow", closeWindow);
wv.init("window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));");

// Convert to Base64 to ensure it loads correctly on Windows
const b64 = Buffer.from(htmlContent).toString("base64");
wv.navigate(`data:text/html;base64,${b64}`);

console.log("Window created: Hello");
wv.run();
console.log("Window closed");
