# Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def key(s: String) raises -> List[Int]:
    var out = List[Int]()
    for p in s.split("."):
        out.append(Int(p))
    return out^


def less(a: String, b: String) -> Bool:
    try:
        var ka = key(a)
        var kb = key(b)
        var n = min(len(ka), len(kb))
        for i in range(n):
            if ka[i] != kb[i]:
                return ka[i] < kb[i]
        return len(ka) < len(kb)
    except:
        return False


def main() raises:
    var data: List[String] = [
        "1.3.6.1.4.1.11.2.17.19.3.4.0.10",
        "1.3.6.1.4.1.11.2.17.5.2.0.79",
        "1.3.6.1.4.1.11.2.17.19.3.4.0.4",
        "1.3.6.1.4.1.11150.3.4.0.1",
        "1.3.6.1.4.1.11.2.17.19.3.4.0.1",
        "1.3.6.1.4.1.11150.3.4.0",
    ]
    sort(data, cmp_fn=less)
    for s in data:
        print(s)
