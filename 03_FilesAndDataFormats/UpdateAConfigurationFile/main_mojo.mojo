# Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Works in a fresh work_mojo/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_mojo/ (retries removal: Windows can briefly hold a deleted file).
# Mojo 1.2 has no regex library, so the option pattern is matched by hand.


from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.time import sleep


struct Entry(Copyable, Movable):
    var text: String  # the line, or the option name
    var value: String
    var has_value: Bool
    var is_option: Bool
    var disabled: Bool

    def __init__(
        out self,
        text: String,
        value: String,
        has_value: Bool,
        is_option: Bool,
        disabled: Bool,
    ):
        self.text = text
        self.value = value
        self.has_value = has_value
        self.is_option = is_option
        self.disabled = disabled

    def render(self) -> String:
        if not self.is_option:
            return self.text
        var s = String()
        if self.disabled:
            s += "; "
        s += self.text
        if self.has_value:
            s += " " + self.value
        return s


struct Match(Copyable, Movable):
    var ok: Bool
    var disabled: Bool
    var name: String
    var value: String
    var has_value: Bool

    def __init__(out self):
        self.ok = False
        self.disabled = False
        self.name = ""
        self.value = ""
        self.has_value = False


def is_space(c: UInt8) -> Bool:
    return c == 32 or (c >= 9 and c <= 13)


def is_word(c: UInt8) -> Bool:
    return (
        (c >= 48 and c <= 57)
        or (c >= 65 and c <= 90)
        or (c >= 97 and c <= 122)
        or c == 95
    )


# the Python regex ^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$
def match_option(s: String) -> Match:
    var r = Match()
    var b = s.as_bytes()
    var n = len(b)
    var i = 0
    while i < n and is_space(b[i]):
        i += 1
    var j = i
    while j < n and b[j] == 59:
        j += 1
    r.disabled = j > i
    i = j
    while i < n and is_space(b[i]):
        i += 1
    var k = i
    while k < n and is_word(b[k]):
        k += 1
    if k == i:
        return r^
    r.name = String(s[byte=i:k])
    if k == n:
        r.ok = True
        return r^
    if not is_space(b[k]):
        return r^
    var m = k
    while m < n and is_space(b[m]):
        m += 1
    var e = n
    while e > m and is_space(b[e - 1]):
        e -= 1
    r.ok = True
    if m < e:
        r.value = String(s[byte=m:e])
        r.has_value = True
    return r^


def find_option(contents: List[Entry], name: String) -> Int:
    for i in range(len(contents)):
        if contents[i].is_option and contents[i].text == name:
            return i
    return -1


def set_option(
    mut contents: List[Entry],
    name: String,
    value: String,
    has_value: Bool,
    disabled: Bool,
):
    var upper = name.upper()
    var i = find_option(contents, upper)
    if i >= 0:
        contents[i].value = value
        contents[i].has_value = has_value
        contents[i].disabled = disabled
    else:
        contents.append(Entry(upper, value, has_value, True, disabled))


def parse_line(mut contents: List[Entry], line: String):
    var b = line.as_bytes()
    var lo = 0
    var hi = len(b)
    while lo < hi and is_space(b[lo]):
        lo += 1
    while hi > lo and is_space(b[hi - 1]):
        hi -= 1
    # keep printable ASCII (and white space) only, like Python's string.printable
    var clean = List[UInt8]()
    for i in range(lo, hi):
        var c = b[i]
        if (c >= 32 and c < 127) or (c >= 9 and c <= 13):
            clean.append(c)
    var s = String(unsafe_from_utf8=clean)
    var m = match_option(s)
    if m.ok:
        var name = m.name.upper()
        if find_option(contents, name) < 0:
            set_option(contents, name, m.value, m.has_value, m.disabled)
    elif not s.startswith(";"):
        contents.append(Entry(String(line.rstrip()), "", False, False, False))


# Remove the work folder, retrying (Windows can briefly hold a deleted file).
def remove_work() raises:
    for _ in range(50):
        try:
            if exists("work_mojo/config.txt"):
                remove("work_mojo/config.txt")
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


def main() raises:
    remove_work()
    if not exists("work_mojo"):
        mkdir("work_mojo")
    var source: String
    with open("rsc/config.txt", "r") as f:
        source = f.read()
    with open("work_mojo/config.txt", "w") as f:
        f.write(source)
    var text: String
    with open("work_mojo/config.txt", "r") as f:
        text = f.read()
    var lines = text.split("\n")
    var n = len(lines)
    if n > 0 and lines[n - 1] == "":
        n -= 1
    var contents = List[Entry]()
    for i in range(n):
        parse_line(contents, String(lines[i]))
    set_option(contents, "needspeeling", "", False, True)
    set_option(contents, "seedsremoved", "", False, False)
    set_option(contents, "numberofbananas", "1024", True, False)
    set_option(contents, "numberofstrawberries", "62000", True, False)
    var out = List[String]()
    for i in range(len(contents)):
        out.append(contents[i].render())
    with open("work_mojo/config.txt", "w") as f:
        f.write("\n".join(out) + "\n")
    with open("work_mojo/config.txt", "r") as f:
        print(f.read(), end="")
    remove_work()
