# Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The scoring is two plain passes (green, then amber) over lists of code points instead of the Python mapAccumL pipeline.


def chars(s: String) -> List[String]:
    var out: List[String] = []
    for c in s.codepoints():
        out.append(String(c))
    return out^


def wordle_score(target: String, guess: String) -> List[Int]:
    var t = chars(target)
    var g = chars(guess)
    var scores: List[Int] = []
    var residue: List[String] = []
    # green pass: 2 where target and guess match, else remember the target char
    for i in range(len(g)):
        if t[i] == g[i]:
            scores.append(2)
        else:
            scores.append(0)
            residue.append(t[i])
    # amber pass: 1 if the guess char is still in the unmatched residue
    for i in range(len(g)):
        if scores[i] == 2:
            continue
        for j in range(len(residue)):
            if residue[j] == g[i]:
                scores[i] = 1
                _ = residue.pop(j)
                break
    return scores^


def wordle_report(target: String, guess: String) raises -> String:
    if len(chars(target)) != 5:
        return target + ": Expected 5 character target."
    elif len(chars(guess)) != 5:
        return guess + ": Expected 5 character guess."
    var scores = wordle_score(target, guess)
    var nums = String("[")
    var names = String("")
    for i in range(len(scores)):
        if i > 0:
            nums += ", "
            names += " "
        nums += String(scores[i])
        if scores[i] == 2:
            names += "green"
        elif scores[i] == 1:
            names += "amber"
        else:
            names += "gray"
    nums += "]"
    return target + " -> " + guess + " -> " + nums + " -> " + names


def main() raises:
    print("Target -> Guess -> Scores")
    print()
    var pairs: List[List[String]] = [
        ["ALLOW", "LOLLY"],
        ["CHANT", "LATTE"],
        ["ROBIN", "ALERT"],
        ["ROBIN", "SONIC"],
        ["ROBIN", "ROBIN"],
        ["BULLY", "LOLLY"],
        ["ADAPT", "SÅLÅD"],
        ["Ukraine", "Ukraíne"],
        ["BBAAB", "BBBBBAA"],
        ["BBAABBB", "AABBBAA"],
    ]
    for p in pairs:
        print(wordle_report(p[0], p[1]))
