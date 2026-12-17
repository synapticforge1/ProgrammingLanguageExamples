# Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def remove_comments(line: String, sep: String) -> String:
    var result = line
    for s in sep.codepoint_slices():
        var i = result.find(s)
        if i >= 0:
            var cut = String(result[byte=0:i])
            result = cut
    return String(result.strip())


def main():
    print(remove_comments("apples ; pears # and bananas", ";#"))
    print(remove_comments("apples ; pears # and bananas", "!"))
