// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"io"
	"net/http"
	"os"
	"regexp"
	"time"
)

const url = "https://www.timeanddate.com/worldclock/timezone/utc"
const saved = "rsc/utc_page.html"

func fetchLive() (string, error) {
	client := &http.Client{Timeout: 15 * time.Second}
	req, err := http.NewRequest("GET", url, nil)
	if err != nil {
		return "", err
	}
	req.Header.Set("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36")
	resp, err := client.Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()
	if resp.StatusCode != 200 {
		return "", fmt.Errorf("HTTP %d", resp.StatusCode)
	}
	b, err := io.ReadAll(resp.Body)
	return string(b), err
}

func main() {
	offline := os.Getenv("RC_OFFLINE") == "1"
	for _, a := range os.Args[1:] {
		if a == "--offline" {
			offline = true
		}
	}
	page, ok := "", false
	if !offline {
		var err error
		page, err = fetchLive()
		ok = err == nil
		if !ok {
			fmt.Fprintln(os.Stderr, "live fetch failed, using saved page "+saved+": "+err.Error())
		}
	}
	if !ok {
		b, err := os.ReadFile(saved)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		page = string(b)
	}
	t := regexp.MustCompile(`id=ct\s[^>]*>([^<]*)<`).FindStringSubmatch(page)
	d := regexp.MustCompile(`id=ctdat>([^<]*)<`).FindStringSubmatch(page)
	if t == nil || d == nil {
		fmt.Fprintln(os.Stderr, "time not found in page")
		os.Exit(1)
	}
	fmt.Printf("%s %s UTC\n", d[1], t[1])
}
