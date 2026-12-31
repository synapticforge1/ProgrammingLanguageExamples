// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
// The markup is matched with plain string searches (no regex crate).
use std::fs;

// strip <...> tags and decode &amp;, like RC's fix()
fn fix(x: &str) -> String {
    let mut out = String::new();
    let mut in_tag = false;
    for c in x.chars() {
        match c {
            '<' => in_tag = true,
            '>' if in_tag => in_tag = false,
            _ if !in_tag => out.push(c),
            _ => {}
        }
    }
    out.replace("&amp;", "&")
}

struct YahooResult {
    title: String,
    content: String,
    url: String,
}

struct YahooSearch {
    query: String,
    page: u32,
    #[allow(dead_code)]
    url: String, // the live URL this page would have been fetched from (not used, see above)
    content: String,
}

impl YahooSearch {
    fn new(query: &str, page: u32) -> YahooSearch {
        YahooSearch {
            query: query.to_string(),
            page,
            url: format!("http://search.yahoo.com/search?p={}&b={}", query, (page - 1) * 10 + 1),
            content: fs::read_to_string(format!("rsc/yahoo_results_p{}.html", page)).expect("saved page"),
        }
    }

    // <a class="yschttl spt" href="...">TITLE</a></h3></div>SUMMARY</div> ... <span class=url>URL</span>
    fn search_results(&self) -> Vec<YahooResult> {
        let mut results = Vec::new();
        let mut rest = self.content.as_str();
        while let Some(a) = rest.find("<a class=\"yschttl spt\" href=\"") {
            let r = &rest[a..];
            let Some(t) = r.find("\">") else { break };
            let r = &r[t + 2..];
            let Some(b) = r.find("</a></h3></div>") else { break };
            let title = &r[..b];
            let r = &r[b + "</a></h3></div>".len()..];
            let Some(c) = r.find("</div>") else { break };
            let summary = &r[..c];
            let r = &r[c..];
            let Some(u) = r.find("<span class=url>") else { break };
            let r = &r[u + "<span class=url>".len()..];
            let Some(e) = r.find("</span>") else { break };
            results.push(YahooResult { title: fix(title), content: fix(summary), url: fix(&r[..e]) });
            rest = &r[e..];
        }
        results
    }

    fn next_page(&self) -> YahooSearch {
        YahooSearch::new(&self.query, self.page + 1)
    }
}

fn show(x: &YahooSearch) {
    println!("Page {}", x.page);
    for r in x.search_results() {
        println!("Title: {}", r.title);
        println!("Summary: {}", r.content);
        println!("URL: {}", r.url);
        println!();
    }
}

fn main() {
    let x = YahooSearch::new("rosetta code", 1);
    show(&x);
    show(&x.next_page());
}
