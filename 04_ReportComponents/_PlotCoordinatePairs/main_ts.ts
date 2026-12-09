import { Webview } from "jsr:@webview/webview@0.9.0";
import { join } from "jsr:@std/path@1.1.4";

// 1. Generate Data
const xData = Array.from({length: 81}, (_, i) => {
    const t = i * 0.125;
    return Math.round(10 * Math.exp(-0.15 * t) * Math.cos(t) * 100) / 100;
});
const yData = Array.from({length: 81}, (_, i) => Math.round(i * 0.125 * 100) / 100);

// 2. Read and Prepare HTML
const rscPath = join(Deno.cwd(), "rsc", "index.html");
const htmlContent = await Deno.readTextFile(rscPath);

const finalHtml = htmlContent
    .replace("DATA_X", JSON.stringify(xData))
    .replace("DATA_Y", JSON.stringify(yData));

// 3. Launch Webview using Data URI
try {
    const webview = new Webview();
    webview.title = "Deno Plotter";
    
    // Encode HTML to base64 to avoid character issues in the URL
    const encodedHtml = btoa(encodeURIComponent(finalHtml).replace(/%([0-9A-F]{2})/g, (_, p1) => 
        String.fromCharCode(parseInt(p1, 16))
    ));
    
    webview.navigate(`data:text/html;base64,${encodedHtml}`);
    webview.run();
} catch (e) {
    console.error("Failed to launch webview:", e);
} finally {
    Deno.exit(0);
}