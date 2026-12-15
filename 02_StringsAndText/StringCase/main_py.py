# Rosetta Code: String case - https://rosettacode.org/wiki/String_case
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import string

if __name__=="__main__":
    s: string = "alphaBETA"
    print(s.upper()) # => "ALPHABETA"
    print(s.lower()) # => "alphabeta"

    print(s.swapcase()) # => "ALPHAbeta"

    print("fOo bAR".capitalize()) # => "Foo bar"
    print("fOo bAR".title()) # => "Foo Bar"

    print(string.capwords("fOo bAR")) # => "Foo Bar"

    print("foo's bar".title())          # => "Foo'S Bar"
    print(string.capwords("foo's bar")) # => "Foo's Bar"
