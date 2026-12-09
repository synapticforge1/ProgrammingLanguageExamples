import { Webview } from "jsr:@webview/webview@0.9.0";
import { join, fromFileUrl, dirname } from "jsr:@std/path@1.1.3";
import { encodeBase64 } from "jsr:@std/encoding@1.0.10/base64";

const __dirname = dirname(fromFileUrl(import.meta.url));
const htmlPath = join(__dirname, "rsc\\index.html");
const htmlContent = await Deno.readTextFile(htmlPath);

const wv = new Webview();
wv.title = "Deno Window";
wv.size = { width: 800, height: 600, hint: 0 };

// Convert to Base64 to ensure it loads correctly on Windows
const b64 = encodeBase64(new TextEncoder().encode(htmlContent));
wv.navigate(`data:text/html;base64,${b64}`);

wv.run();