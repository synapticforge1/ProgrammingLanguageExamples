// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
import Foundation

func fix(_ x: String) -> String {
    let stripped = x.replacingOccurrences(of: "<[^<]*?>", with: "", options: .regularExpression)
    return stripped.replacingOccurrences(of: "&amp;", with: "&")
}

struct YahooResult {
    let title: String
    let content: String
    let url: String
}

struct YahooSearch {
    let query: String
    let page: Int
    let url: String  // the live URL this page would have been fetched from (not used, see above)
    let content: String

    init(_ query: String, page: Int = 1) {
        self.query = query
        self.page = page
        self.url = "http://search.yahoo.com/search?p=\(query)&b=\((page - 1) * 10 + 1)"
        self.content = (try? String(contentsOfFile: "rsc/yahoo_results_p\(page).html", encoding: .utf8)) ?? ""
    }

    var searchResults: [YahooResult] {
        let pattern = "<a class=\"yschttl spt\" href=\".+?\">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>"
        let re = try! NSRegularExpression(pattern: pattern)
        let ns = content as NSString
        return re.matches(in: content, range: NSRange(location: 0, length: ns.length)).map { m in
            YahooResult(title: fix(ns.substring(with: m.range(at: 1))),
                        content: fix(ns.substring(with: m.range(at: 2))),
                        url: fix(ns.substring(with: m.range(at: 3))))
        }
    }

    var nextPage: YahooSearch { YahooSearch(query, page: page + 1) }
}

func show(_ x: YahooSearch) {
    print("Page \(x.page)")
    for r in x.searchResults {
        print("Title: \(r.title)")
        print("Summary: \(r.content)")
        print("URL: \(r.url)")
        print("")
    }
}

let x = YahooSearch("rosetta code")
show(x)
show(x.nextPage)
