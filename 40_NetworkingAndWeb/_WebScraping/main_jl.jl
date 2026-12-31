# Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
# Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Julia's stdlib Downloads (libcurl) does the live fetch.
using Downloads

const URL = "https://www.timeanddate.com/worldclock/timezone/utc"
const SAVED = "rsc/utc_page.html"

function main()
    offline = get(ENV, "RC_OFFLINE", "") == "1" || "--offline" in ARGS
    page = nothing
    if !offline
        try
            io = IOBuffer()
            Downloads.download(URL, io; timeout = 15,
                headers = ["User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36"])
            page = String(take!(io))
        catch e
            println(stderr, "live fetch failed, using saved page $SAVED: ", sprint(showerror, e))
        end
    end
    page === nothing && (page = read(SAVED, String))

    t = match(r"id=ct\s[^>]*>([^<]*)<", page)
    d = match(r"id=ctdat>([^<]*)<", page)
    if t === nothing || d === nothing
        println(stderr, "time not found in page")
        exit(1)
    end
    println(d.captures[1], " ", t.captures[1], " UTC")
end

main()
