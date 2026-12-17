# Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def alphabet() -> List[UInt8]:
    var st = List[UInt8]()
    for i in range(26):
        st.append(UInt8(97 + i))
    return st^


def m2f_e(s: String, var st: List[UInt8]) -> List[Int]:
    var out = List[Int]()
    for ch in s.as_bytes():
        var idx = 0
        for j in range(len(st)):
            if st[j] == ch:
                idx = j
                break
        out.append(idx)
        var c = st.pop(idx)
        st.insert(0, c)
    return out^


def m2f_d(sq: List[Int], var st: List[UInt8]) -> String:
    var bytes = List[UInt8]()
    for i in sq:
        bytes.append(st[i])
        var c = st.pop(i)
        st.insert(0, c)
    return String(unsafe_from_utf8=bytes)


def main() raises:
    var words: List[String] = ["broood", "bananaaa", "hiphophiphop"]
    for s in words:
        var encode = m2f_e(s, alphabet())
        var q = repr(s)
        var pad = String("")
        for _ in range(14 - q.byte_length()):
            pad += " "
        print(pad + q, "encodes to", encode, end=", ")
        var decode = m2f_d(encode, alphabet())
        print("decodes back to", repr(decode))
        if s != decode:
            raise Error("Whoops!")
