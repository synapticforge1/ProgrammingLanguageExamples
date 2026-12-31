# Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
# Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
def main [--offline] {
    let url = "https://www.timeanddate.com/worldclock/timezone/utc"
    let saved = "rsc/utc_page.html"
    let off = $offline or (($env.RC_OFFLINE? | default "") == "1")
    mut page = ""
    if not $off {
        try {
            $page = (http get --max-time 15sec --headers [User-Agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36"] --raw $url)
        } catch {|e|
            print -e $"live fetch failed, using saved page ($saved): ($e.msg)"
        }
    }
    if ($page | is-empty) { $page = (open --raw $saved) }

    let t = ($page | parse --regex 'id=ct\s[^>]*>(?<v>[^<]*)<')
    let d = ($page | parse --regex 'id=ctdat>(?<v>[^<]*)<')
    if ($t | is-empty) or ($d | is-empty) {
        print -e "time not found in page"
        exit 1
    }
    print $"($d.0.v) ($t.0.v) UTC"
}
