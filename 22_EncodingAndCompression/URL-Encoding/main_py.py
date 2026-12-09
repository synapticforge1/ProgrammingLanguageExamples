import urllib.parse

def main():
    url = "http://foo bar/"
    print(urllib.parse.quote(url, safe='')) # note: encodes space to %20 not +

if __name__ == "__main__":
    main()