// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
#include <fstream>
#include <iostream>
#include <regex>
#include <sstream>
#include <string>
#include <vector>

std::string fix(const std::string& x) {
    std::string s = std::regex_replace(x, std::regex("<[^<]*?>"), "");
    std::string out;
    for (size_t i = 0; i < s.size();) {
        if (s.compare(i, 5, "&amp;") == 0) { out += '&'; i += 5; }
        else out += s[i++];
    }
    return out;
}

struct YahooResult {
    std::string title, content, url;
};

class YahooSearch {
public:
    std::string query;
    int page;
    std::string url;  // the live URL this page would have been fetched from (not used, see above)
    std::string content;

    YahooSearch(const std::string& q, int p = 1) : query(q), page(p) {
        url = "http://search.yahoo.com/search?p=" + query + "&b=" + std::to_string((page - 1) * 10 + 1);
        std::ifstream in("rsc/yahoo_results_p" + std::to_string(page) + ".html");
        std::stringstream ss;
        ss << in.rdbuf();
        content = ss.str();
    }

    std::vector<YahooResult> searchResults() const {
        std::vector<YahooResult> results;
        std::regex re("<a class=\"yschttl spt\" href=\".+?\">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>");
        for (std::sregex_iterator it(content.begin(), content.end(), re), end; it != end; ++it)
            results.push_back({fix((*it)[1]), fix((*it)[2]), fix((*it)[3])});
        return results;
    }

    YahooSearch nextPage() const { return YahooSearch(query, page + 1); }
};

void show(const YahooSearch& x) {
    std::cout << "Page " << x.page << "\n";
    for (const auto& r : x.searchResults())
        std::cout << "Title: " << r.title << "\nSummary: " << r.content << "\nURL: " << r.url << "\n\n";
}

int main() {
    YahooSearch x("rosetta code");
    show(x);
    show(x.nextPage());
}
