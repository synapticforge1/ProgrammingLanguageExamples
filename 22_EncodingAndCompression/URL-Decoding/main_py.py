# Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D33): loops over the task's three test strings (one output line each) and writes stdout as UTF-8.
import sys
from urllib.parse import unquote

if __name__=="__main__":
    sys.stdout.reconfigure(encoding='utf-8')
    for s in ('http%3A%2F%2Ffoo%20bar%2F', 'google.com/search?q=%60Abdu%27l-Bah%C3%A1', '%25%32%35'):
        print(unquote(s))
