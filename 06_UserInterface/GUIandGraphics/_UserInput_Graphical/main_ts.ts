// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): the page fills its two fields itself, waits one second, presses Submit; uiSubmit prints the values it received and closes the window (it opened a MessageBox, and the unused user32 code for it is gone).
// Changed (D92): Node's standard library replaces Deno's.
import { Webview } from "jsr:@webview/webview@0.9.0";
import { Buffer } from "node:buffer";
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const htmlPath = join(__dirname, "rsc", "index.html");

const htmlContent = await readFile(htmlPath, "utf8");

const wv = new Webview();
wv.title = "Deno Input Example";
wv.size = { width: 400, height: 300, hint: 0 };

// Fill the fields and press Submit after one second (no human at the keyboard).
wv.init(`window.addEventListener("load", () => {
  document.getElementById("numInput").value = "75000";
  document.getElementById("strInput").value = "Hello, World";
  setTimeout(() => document.getElementById("submitBtn").click(), 1000);
});`);

console.log("Window created");

// 2. Use the values the page sends back
wv.bind("uiSubmit", (num: string, str: string) => {
    console.log(`String entered: ${str}`);
    console.log(`Integer entered: ${parseInt(num, 10)}`);
    wv.destroy();
});

const b64 = Buffer.from(htmlContent).toString("base64");
wv.navigate(`data:text/html;base64,${b64}`);

wv.run();
console.log("Window closed");
