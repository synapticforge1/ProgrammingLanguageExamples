import urllib.request

url = "http://wiki.puzzlers.org/pub/wordlists/unixdict.txt"
response = urllib.request.urlopen(url)
words = response.read().decode().split("\n")

anagram = {}
for word in words:
    sorted_word = sorted(word)
    anagram.setdefault(tuple(sorted_word), []).append(word)

count = max(len(ana) for ana in anagram.values()) if anagram else 0
for ana in anagram.values():
    if len(ana) >= count:
        print(ana)