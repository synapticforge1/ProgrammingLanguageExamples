// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): a script injected into the page reads the menu back, clicks item 3 and closes the window after
// about a second; the program prints the check lines instead of showing a MessageBox.
// Changed (D92): runs in Bun, with the npm package webview-bun and Node's standard library.
import { Buffer } from "node:buffer";
import { readFile } from "node:fs/promises";
import { Webview } from "webview-bun";
import { lib } from "webview-bun/src/ffi.ts";

const wv = new Webview();
// Ends wv.run(), which then destroys the window. wv.destroy() here would free this callback while it is still running.
const closeWindow = () => lib.symbols.webview_terminate(wv.unsafeHandle);
wv.title = "M E N U";
wv.size = { width: 500, height: 450, hint: 0 };
console.log("Window created: M E N U");

// Re-bind the uiSubmit function
wv.bind("uiSubmit", (choice: string) => {
    console.log(`You chose : ${choice}`);
});
wv.bind("uiLog", (line: string) => { console.log(line); });
wv.bind("uiClose", closeWindow);

// The page drives itself: read the menu items back, choose item 3 as the user would, then close after a second.
wv.init(`window.addEventListener("load", () => {
    const items = [...document.querySelectorAll(".dropdown-item")];
    uiLog(["Menu items: " + items.length, ...items.map(i => i.textContent), "Menu item invoked: 3"].join("\\n"));
    setTimeout(() => items[2].click(), 200);
    setTimeout(() => uiClose(), 1200);
});`);

// Read the file and convert to Base64 to force it to show up
const htmlContent = await readFile("rsc/index.html", "utf8");
const base64Html = Buffer.from(htmlContent).toString("base64");
wv.navigate(`data:text/html;base64,${base64Html}`);

wv.run();
console.log("Window closed");
