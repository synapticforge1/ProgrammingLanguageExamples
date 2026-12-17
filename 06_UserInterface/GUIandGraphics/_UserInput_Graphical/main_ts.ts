// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): the page fills its two fields itself, waits one second, presses Submit; uiSubmit prints the values it received and closes the window (it opened a MessageBox, and the unused user32 code for it is gone).
import { Webview } from "jsr:@webview/webview@0.9.0";
import { join, fromFileUrl, dirname } from "jsr:@std/path@1.1.3";
import { encodeBase64 } from "jsr:@std/encoding@1.0.10/base64";

const __dirname = dirname(fromFileUrl(import.meta.url));
const htmlPath = join(__dirname, "rsc", "index.html");

const htmlContent = await Deno.readTextFile(htmlPath);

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

const b64 = encodeBase64(new TextEncoder().encode(htmlContent));
wv.navigate(`data:text/html;base64,${b64}`);

wv.run();
console.log("Window closed");
