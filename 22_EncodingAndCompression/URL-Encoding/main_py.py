# Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D33): loops over two test strings (added "Hello, World! ~-._*'()+ é€"); quote() keeps "-._~", so those four are percent-encoded too (task: only 0-9, A-Z, a-z stay).
import urllib.parse

def main():
    for url in ["http://foo bar/", "Hello, World! ~-._*'()+ é€"]:
        encoded = urllib.parse.quote(url, safe='') # note: encodes space to %20 not +
        for c in "-._~":
            encoded = encoded.replace(c, "%%%02X" % ord(c))
        print(encoded)

if __name__ == "__main__":
    main()
