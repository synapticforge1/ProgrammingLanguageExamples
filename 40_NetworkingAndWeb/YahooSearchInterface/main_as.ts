// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, and WASI has no network, so the live
// site is not used: page N of the search is read from the saved sample page yahoo_results_p<N>.html (WASI file calls, --dir .).
// AssemblyScript has no regular expressions, so the markup is matched with plain string searches.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

// Read a whole file from the preopened directory (fd 3) through WASI.
function readTextFile(name: string): string {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return "";
  const fd = load<u32>(fdPtr);
  const chunk: i32 = 65536;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let text = "";
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(fd, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = load<u32>(nreadPtr);
    if (n == 0) break;
    text += String.UTF8.decodeUnsafe(changetype<usize>(buf), n);
  }
  fd_close(fd);
  return text;
}

// strip <...> tags and decode &amp;, like RC's fix()
function fix(x: string): string {
  let out = "";
  let i = 0;
  while (i < x.length) {
    if (x.charCodeAt(i) == 60) { // '<'
      while (i < x.length && x.charCodeAt(i) != 62) i++; // '>'
      i++;
    } else if (x.startsWith("&amp;", i)) {
      out += "&";
      i += 5;
    } else {
      out += x.charAt(i);
      i++;
    }
  }
  return out;
}

class YahooResult {
  constructor(public title: string, public content: string, public url: string) {}
}

class YahooSearch {
  url: string;
  content: string;

  constructor(public query: string, public page: i32 = 1) {
    // the live URL this page would have been fetched from (not used, see above)
    this.url = "http://search.yahoo.com/search?p=" + query + "&b=" + ((page - 1) * 10 + 1).toString();
    this.content = readTextFile("yahoo_results_p" + page.toString() + ".html");
  }

  // <a class="yschttl spt" href="...">TITLE</a></h3></div>SUMMARY</div> ... <span class=url>URL</span>
  searchResults(): YahooResult[] {
    const results: YahooResult[] = [];
    const s = this.content;
    let pos = 0;
    while (true) {
      const a = s.indexOf('<a class="yschttl spt" href="', pos);
      if (a < 0) break;
      let t = s.indexOf('">', a);
      if (t < 0) break;
      t += 2;
      const b = s.indexOf("</a></h3></div>", t);
      if (b < 0) break;
      const sum = b + 15;
      const c = s.indexOf("</div>", sum);
      if (c < 0) break;
      let u = s.indexOf("<span class=url>", c);
      if (u < 0) break;
      u += 16;
      const ue = s.indexOf("</span>", u);
      if (ue < 0) break;
      results.push(new YahooResult(fix(s.substring(t, b)), fix(s.substring(sum, c)), fix(s.substring(u, ue))));
      pos = ue;
    }
    return results;
  }

  nextPage(): YahooSearch {
    return new YahooSearch(this.query, this.page + 1);
  }
}

function show(x: YahooSearch): void {
  console.log("Page " + x.page.toString());
  const rs = x.searchResults();
  for (let i = 0; i < rs.length; i++) {
    console.log("Title: " + rs[i].title);
    console.log("Summary: " + rs[i].content);
    console.log("URL: " + rs[i].url);
    console.log("");
  }
}

const x = new YahooSearch("rosetta code");
show(x);
show(x.nextPage());
