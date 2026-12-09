import { Webview } from "jsr:@webview/webview@0.9.0";
import { join, fromFileUrl, dirname } from "jsr:@std/path@1.1.3";
import { encodeBase64 } from "jsr:@std/encoding@1.0.10/base64";

// 1. Change parameters to "pointer" for the strings
const user32 = Deno.dlopen("user32.dll", {
  "MessageBoxW": {
    parameters: ["pointer", "pointer", "pointer", "u32"],
    result: "i32",
  }
});

/**
 * Converts a string to a null-terminated Uint16Array,
 * then returns a pointer to its underlying buffer.
 */
function toUtf16Pointer(str: string): Deno.PointerValue {
  const buf = new Uint16Array(str.length + 1);
  for (let i = 0; i < str.length; i++) buf[i] = str.charCodeAt(i);
  buf[str.length] = 0;
  
  // This gets the raw memory address of the buffer
  return Deno.UnsafePointer.of(buf);
}

const __dirname = dirname(fromFileUrl(import.meta.url));
const htmlPath = join(__dirname, "rsc", "index.html");

const htmlContent = await Deno.readTextFile(htmlPath);

const wv = new Webview();
wv.title = "Deno Input Example";
wv.size = { width: 400, height: 300, hint: 0 };

// 2. Use the pointers in the bind function
wv.bind("uiSubmit", (num: string, str: string) => {
    const titlePtr = toUtf16Pointer("Results");
    const messagePtr = toUtf16Pointer(`Your input:\n ${num} ${str}`);
    
    // Passing pointers avoids the ArrayBufferView/SharedArrayBuffer linting mess
    user32.symbols.MessageBoxW(null, messagePtr, titlePtr, 0);
});

const b64 = encodeBase64(new TextEncoder().encode(htmlContent));
wv.navigate(`data:text/html;base64,${b64}`);

wv.run();