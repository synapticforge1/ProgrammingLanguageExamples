# Rosetta Code: String case - https://rosettacode.org/wiki/String_case
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# String has upper() and lower(); swapcase, capitalize, title and capwords are not in Mojo 1.2, so they are written
# here for ASCII letters.


def is_upper(c: Int) -> Bool:
    return c >= 65 and c <= 90


def is_lower(c: Int) -> Bool:
    return c >= 97 and c <= 122


def is_letter(c: Int) -> Bool:
    return is_upper(c) or is_lower(c)


def swapcase(s: String) -> String:
    var out = String()
    for b in s.as_bytes():
        var c = Int(b)
        if is_lower(c):
            c -= 32
        elif is_upper(c):
            c += 32
        out += chr(c)
    return out


def capitalize(s: String) -> String:
    if s.byte_length() == 0:
        return s
    return String(s[byte=0:1]).upper() + String(s[byte=1:]).lower()


# Python str.title(): a letter starts a word when the previous character is not a letter.
def title(s: String) -> String:
    var out = String()
    var prev_letter = False
    for b in s.as_bytes():
        var c = Int(b)
        if is_letter(c):
            if prev_letter:
                out += chr(c + 32 if is_upper(c) else c)
            else:
                out += chr(c - 32 if is_lower(c) else c)
            prev_letter = True
        else:
            out += chr(c)
            prev_letter = False
    return out


# string.capwords(): split on whitespace, capitalize each word, join with one space.
def capwords(s: String) -> String:
    var out = String()
    var first_word = True
    for w in s.split():
        if not first_word:
            out += " "
        out += capitalize(String(w))
        first_word = False
    return out


def main():
    var s = "alphaBETA"
    print(s.upper())  # => "ALPHABETA"
    print(s.lower())  # => "alphabeta"

    print(swapcase(s))  # => "ALPHAbeta"

    print(capitalize("fOo bAR"))  # => "Foo bar"
    print(title("fOo bAR"))  # => "Foo Bar"

    print(capwords("fOo bAR"))  # => "Foo Bar"

    print(title("foo's bar"))  # => "Foo'S Bar"
    print(capwords("foo's bar"))  # => "Foo's Bar"
