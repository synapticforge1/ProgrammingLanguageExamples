// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { readFileSync } from "node:fs";

// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
function fix(x: string): string {
  return x.replace(/<[^<]*?>/g, "").replaceAll("&amp;", "&");
}

class YahooResult {
  title: string;
  content: string;
  url: string;

  constructor(title: string, content: string, url: string) {
    this.title = title;
    this.content = content;
    this.url = url;
  }
}

class YahooSearch {
  url: string;
  content: string;

  query: string;
  page: number;

  constructor(query: string, page = 1) {
    this.query = query;
    this.page = page;
    // the live URL this page would have been fetched from (not used, see above)
    this.url = `http://search.yahoo.com/search?p=${query}&b=${(page - 1) * 10 + 1}`;
    this.content = readFileSync(`rsc/yahoo_results_p${page}.html`, "utf8");
  }

  get searchResults(): YahooResult[] {
    const re = /<a class="yschttl spt" href=".+?">(.+?)<\/a><\/h3><\/div>(.+?)<\/div>.*?<span class=url>(.+?)<\/span>/g;
    return [...this.content.matchAll(re)].map((m) => new YahooResult(fix(m[1]), fix(m[2]), fix(m[3])));
  }

  get nextPage(): YahooSearch {
    return new YahooSearch(this.query, this.page + 1);
  }
}

function show(x: YahooSearch): void {
  console.log(`Page ${x.page}`);
  for (const r of x.searchResults) {
    console.log(`Title: ${r.title}`);
    console.log(`Summary: ${r.content}`);
    console.log(`URL: ${r.url}`);
    console.log();
  }
}

const x = new YahooSearch("rosetta code");
show(x);
show(x.nextPage);
