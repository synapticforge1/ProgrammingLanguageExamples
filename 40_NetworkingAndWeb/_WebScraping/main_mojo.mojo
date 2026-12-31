# Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Differs from main_py.py: Mojo has no HTTP client or regex in its standard library, so it always reads the saved page rsc/utc_page.html (the same page RC_OFFLINE=1 selects) and finds the two ids with string searches (D73).

comptime SAVED = "rsc/utc_page.html"


def text_after(page: String, marker: String) -> Optional[String]:
    """Text between the '>' that ends the tag holding `marker` and the next '<'."""
    var at = page.find(marker)
    if at < 0:
        return None
    var start = at + marker.byte_length()
    var gt = page.find(">", start)
    if gt < 0:
        return None
    var lt = page.find("<", gt + 1)
    if lt < 0:
        return None
    return String(page[byte = gt + 1 : lt])


def main() raises:
    var page: String
    with open(SAVED, "r") as f:
        page = f.read()
    var t = text_after(page, "id=ct ")
    var d = text_after(page, "id=ctdat")
    if t and d:
        print(d.value() + " " + t.value() + " UTC")
    else:
        print("time not found in page")
