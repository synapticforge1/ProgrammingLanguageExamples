# Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def remove_comments(line, sep):
    for s in sep:
        i = line.find(s)
        if i >= 0:
            line = line[:i]
    return line.strip()

# test
print(remove_comments('apples ; pears # and bananas', ';#'))
print(remove_comments('apples ; pears # and bananas', '!'))
