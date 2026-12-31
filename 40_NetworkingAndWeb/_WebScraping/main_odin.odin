// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The live fetch runs `curl` through core:os (Odin has no HTTP client); the regexes of main_go are replaced by string searches.
package main

import "core:fmt"
import "core:os"
import "core:strings"

URL :: "https://www.timeanddate.com/worldclock/timezone/utc"
SAVED :: "rsc/utc_page.html"

// Run curl and return its stdout, or "" on any failure.
fetch_live :: proc() -> string {
	desc := os.Process_Desc {
		command = {
			"curl", "-sfL", "-m", "15", "-A",
			"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36",
			URL,
		},
	}
	state, out, errout, err := os.process_exec(desc, context.allocator)
	delete(errout)
	if err != nil || !state.success {
		delete(out)
		return ""
	}
	return string(out)
}

// Text between the '>' that ends the tag starting at `tag` and the next '<'.
element_text :: proc(page, tag: string) -> (string, bool) {
	start := strings.index(page, tag)
	if start < 0 {return "", false}
	rest := page[start:]
	gt := strings.index_byte(rest, '>')
	if gt < 0 {return "", false}
	rest = rest[gt + 1:]
	lt := strings.index_byte(rest, '<')
	if lt < 0 {return "", false}
	return rest[:lt], true
}

main :: proc() {
	offline := false
	if v, found := os.lookup_env("RC_OFFLINE", context.allocator); found {
		offline = v == "1"
	}
	for a in os.args[1:] {
		if a == "--offline" {offline = true}
	}

	page := ""
	if !offline {
		page = fetch_live()
		if len(page) == 0 {
			fmt.eprintln("live fetch failed, using saved page", SAVED)
		}
	}
	if len(page) == 0 {
		data, err := os.read_entire_file_from_path(SAVED, context.allocator)
		if err != nil {
			fmt.eprintln("cannot read", SAVED)
			os.exit(1)
		}
		page = string(data)
	}

	t, ok_t := element_text(page, "id=ct ")
	d, ok_d := element_text(page, "id=ctdat")
	if !ok_t || !ok_d {
		fmt.eprintln("time not found in page")
		os.exit(1)
	}
	fmt.printf("%s %s UTC\n", d, t)
}
