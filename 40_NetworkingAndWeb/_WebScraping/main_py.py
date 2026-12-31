# Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
import re
import sys
import urllib.request
import socket

URL = 'https://www.timeanddate.com/worldclock/timezone/utc'
SAVED = 'rsc/utc_page.html'

if __name__ == "__main__":
    offline = os.environ.get('RC_OFFLINE') == '1' or '--offline' in sys.argv[1:]
    text = None
    if not offline:
        try:
            req = urllib.request.Request(URL, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36'})
            with urllib.request.urlopen(req, timeout=10) as page:
                text = page.read().decode('utf-8')
        except (urllib.error.URLError, socket.timeout) as e:
            print(f"live fetch failed, using saved page {SAVED}: {e}", file=sys.stderr)
        except socket.gaierror:
            print("DNS lookup failed. Check your internet connection or the URL.", file=sys.stderr)
    if text is None:
        with open(SAVED, encoding='utf-8') as f:
            text = f.read()
    t = re.search(r'id=ct\s[^>]*>([^<]*)<', text)
    d = re.search(r'id=ctdat>([^<]*)<', text)
    if t and d:
        print(f"{d.group(1)} {t.group(1)} UTC")
    else:
        print("time not found in page", file=sys.stderr)
