# Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no multiset type, so bigram counts are a Dict[String, Int] and the multiset intersection is the sum of minimum counts.


def tokenize(txt: String) -> Dict[String, Int]:
    """Count the bigrams of each word (a one-character word counts as itself)."""
    var counts = Dict[String, Int]()
    for wrd in txt.lower().split(" "):
        var chars = List[String]()
        for cp in String(wrd).codepoints():
            chars.append(String(cp))
        if len(chars) == 1:
            counts[chars[0]] = counts.get(chars[0], 0) + 1
        else:
            for i in range(len(chars) - 1):
                var bg = chars[i] + chars[i + 1]
                counts[bg] = counts.get(bg, 0) + 1
    return counts^


def total(d: Dict[String, Int]) -> Int:
    var n = 0
    for e in d.items():
        n += e.value
    return n


def sorenson_dice(text1: String, text2: String) -> Float64:
    var bc1 = tokenize(text1)
    var bc2 = tokenize(text2)
    var common = 0
    for e in bc1.items():
        var other = bc2.get(e.key, 0)
        common += e.value if e.value < other else other
    return 2.0 * Float64(common) / Float64(total(bc1) + total(bc2))


def fmt6(v: Float64) -> String:
    var n = Int(v * 1000000.0 + 0.5)
    var frac = String(n % 1000000)
    while frac.byte_length() < 6:
        frac = "0" + frac
    return String(n // 1000000) + "." + frac


def main() raises:
    var f = open("rsc/tasklist_sorenson.txt", "r")
    var data = f.read()
    f.close()
    var alltasks = List[String]()
    for line in data.split("\n"):
        alltasks.append(String(line))
    var queries: List[String] = [
        "Primordial primes",
        "Sunkist-Giuliani formula",
        "Sieve of Euripides",
        "Chowder numbers",
    ]
    for q in queries:
        # keep the top 5 by (value, text) descending
        var topv = List[Float64]()
        var topt = List[String]()
        for t in alltasks:
            var v = sorenson_dice(q, t)
            var pos = len(topv)
            while pos > 0 and (
                topv[pos - 1] < v or (topv[pos - 1] == v and topt[pos - 1] < t)
            ):
                pos -= 1
            if pos < 5:
                topv.insert(pos, v)
                topt.insert(pos, t)
                if len(topv) > 5:
                    _ = topv.pop()
                    _ = topt.pop()
        print()
        print(q + ":")
        for i in range(len(topv)):
            print("  " + fmt6(topv[i]) + "  " + topt[i])
