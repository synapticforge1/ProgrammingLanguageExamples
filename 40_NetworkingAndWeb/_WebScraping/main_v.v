// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
import net.http
import os
import regex

const url = 'https://www.timeanddate.com/worldclock/timezone/utc'
const saved = 'rsc/utc_page.html'

fn fetch_live() !string {
	resp := http.fetch(
		url: url
		user_agent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36'
	)!
	if resp.status_code != 200 {
		return error('HTTP ${resp.status_code}')
	}
	return resp.body
}

fn capture(page string, pattern string) ?string {
	mut re := regex.regex_opt(pattern) or { return none }
	start, _ := re.find(page)
	if start < 0 {
		return none
	}
	groups := re.get_group_list()
	if groups.len == 0 {
		return none
	}
	return page[groups[0].start..groups[0].end]
}

fn main() {
	offline := os.getenv('RC_OFFLINE') == '1' || '--offline' in os.args[1..]
	mut page := ''
	if !offline {
		page = fetch_live() or {
			eprintln('live fetch failed, using saved page ${saved}: ${err}')
			''
		}
	}
	if page == '' {
		page = os.read_file(saved) or {
			eprintln('cannot read ${saved}')
			exit(1)
		}
	}
	t := capture(page, r'id=ct\s[^>]*>([^<]*)<') or {
		eprintln('time not found in page')
		exit(1)
	}
	d := capture(page, r'id=ctdat>([^<]*)<') or {
		eprintln('time not found in page')
		exit(1)
	}
	println('${d} ${t} UTC')
}
