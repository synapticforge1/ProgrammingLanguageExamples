// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): the title is "Hello", the window closes itself after about one second (a page timer calls a bound function that destroys the webview) and the program prints the check lines.
// Changed (D92): Node's standard library replaces Deno's.
import { Webview } from "jsr:@webview/webview@0.9.0";
import { Buffer } from "node:buffer";
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const htmlPath = join(__dirname, "rsc\\index.html");
const htmlContent = await readFile(htmlPath, "utf8");

const wv = new Webview();
wv.title = "Hello";
wv.size = { width: 800, height: 600, hint: 0 };
wv.bind("closeWindow", () => wv.destroy());
wv.init("window.addEventListener(\"DOMContentLoaded\", () => setTimeout(() => closeWindow(), 1000));");

// Convert to Base64 to ensure it loads correctly on Windows
const b64 = Buffer.from(htmlContent).toString("base64");
wv.navigate(`data:text/html;base64,${b64}`);

console.log("Window created: Hello");
wv.run();
console.log("Window closed");
