// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
package main

import (
	"fmt"
	"os"
	"regexp"
)

var tagRe = regexp.MustCompile(`<[^<]*?>`)
var resultRe = regexp.MustCompile(`<a class="yschttl spt" href=".+?">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>`)

func fix(x string) string {
	s := tagRe.ReplaceAllString(x, "")
	return regexp.MustCompile(`&amp;`).ReplaceAllString(s, "&")
}

type YahooResult struct {
	Title, Content, URL string
}

type YahooSearch struct {
	Query   string
	Page    int
	URL     string // the live URL this page would have been fetched from (not used, see above)
	content string
}

func NewYahooSearch(query string, page int) *YahooSearch {
	data, err := os.ReadFile(fmt.Sprintf("rsc/yahoo_results_p%d.html", page))
	if err != nil {
		panic(err)
	}
	return &YahooSearch{query, page, fmt.Sprintf("http://search.yahoo.com/search?p=%s&b=%d", query, (page-1)*10+1), string(data)}
}

func (s *YahooSearch) SearchResults() []YahooResult {
	var results []YahooResult
	for _, m := range resultRe.FindAllStringSubmatch(s.content, -1) {
		results = append(results, YahooResult{fix(m[1]), fix(m[2]), fix(m[3])})
	}
	return results
}

func (s *YahooSearch) NextPage() *YahooSearch {
	return NewYahooSearch(s.Query, s.Page+1)
}

func show(x *YahooSearch) {
	fmt.Printf("Page %d\n", x.Page)
	for _, r := range x.SearchResults() {
		fmt.Printf("Title: %s\nSummary: %s\nURL: %s\n\n", r.Title, r.Content, r.URL)
	}
}

func main() {
	x := NewYahooSearch("rosetta code", 1)
	show(x)
	show(x.NextPage())
}
