// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): the title is "Hello", the window closes itself after about one second (a page timer calls a bound function that destroys the webview) and the program prints the check lines.
import { Webview } from "jsr:@webview/webview@0.9.0";
import { join, fromFileUrl, dirname } from "jsr:@std/path@1.1.3";
import { encodeBase64 } from "jsr:@std/encoding@1.0.10/base64";

const __dirname = dirname(fromFileUrl(import.meta.url));
const htmlPath = join(__dirname, "rsc\\index.html");
const htmlContent = await Deno.readTextFile(htmlPath);

const wv = new Webview();
wv.title = "Hello";
wv.size = { width: 800, height: 600, hint: 0 };
wv.bind("closeWindow", () => wv.destroy());
wv.init("window.addEventListener(\"DOMContentLoaded\", () => setTimeout(() => closeWindow(), 1000));");

// Convert to Base64 to ensure it loads correctly on Windows
const b64 = encodeBase64(new TextEncoder().encode(htmlContent));
wv.navigate(`data:text/html;base64,${b64}`);

console.log("Window created: Hello");
wv.run();
console.log("Window closed");
