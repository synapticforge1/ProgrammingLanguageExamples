import { Webview } from "jsr:@webview/webview@0.9.0";
import { encodeBase64 } from "jsr:@std/encoding@1.0.10/base64";

const user32 = Deno.dlopen("user32.dll", {
  "MessageBoxW": { parameters: ["pointer", "buffer", "buffer", "u32"], result: "i32" }
});

function showNative(msg: string) {
  const buf = (s: string) => new Uint16Array([...s, "\0"].map(c => c.charCodeAt(0)));
  user32.symbols.MessageBoxW(null, buf(msg), buf("Selection"), 0);
}

const wv = new Webview();
wv.title = "M E N U";
wv.size = { width: 500, height: 450, hint: 0 };

// Re-bind the uiSubmit function
wv.bind("uiSubmit", (choice: string) => {
    if (choice === "Exit") {
        showNative("Goodbye!");
        wv.destroy();
    } else {
        showNative(`You chose : ${choice}`);
    }
});

// Read the file and convert to Base64 to force it to show up
const htmlContent = await Deno.readTextFile("rsc\\index.html");
const base64Html = encodeBase64(htmlContent);
wv.navigate(`data:text/html;base64,${base64Html}`);

wv.run();