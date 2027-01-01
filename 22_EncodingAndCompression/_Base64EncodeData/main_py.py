# Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D34): with RC_OFFLINE=1, --offline, or when the fetch fails (note on stderr), it reads the saved rsc/favicon.ico instead.
# Changed (D99): the file is fetched over https.
import os
import sys
import urllib.request
import base64

def main():
    url = "https://rosettacode.org/favicon.ico"
    # Add a User-Agent header to mimic a browser
    headers = {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'}

    data = None
    if not (os.environ.get("RC_OFFLINE") or "--offline" in sys.argv):
        try:
            req = urllib.request.Request(url, headers=headers)
            with urllib.request.urlopen(req) as response:
                data = response.read()
        except Exception as e:
            print(f"Fetch failed ({e}); reading rsc/favicon.ico instead", file=sys.stderr)
    if data is None:
        with open("rsc/favicon.ico", "rb") as f:
            data = f.read()
    out_base64 = base64.b64encode(data).decode('utf-8')
    print(out_base64)

if __name__ == "__main__":
    main()
