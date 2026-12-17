# Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Each ranker returns a list of ranks instead of a generator.


def sc_rank(scores: List[Int], start: Int) -> List[Int]:
    var out = List[Int]()
    var rank = start
    for n in range(len(scores)):
        if n == 0 or scores[n] != scores[n - 1]:
            rank = n + start
        out.append(rank)
    return out^


def mc_rank(scores: List[Int], start: Int) -> List[Int]:
    var out = List[Int]()
    var n = 0
    while n < len(scores):
        var end = n
        while end + 1 < len(scores) and scores[end + 1] == scores[n]:
            end += 1
        for _ in range(n, end + 1):
            out.append(end + start)
        n = end + 1
    return out^


def d_rank(scores: List[Int], start: Int) -> List[Int]:
    var out = List[Int]()
    var rank = start - 1
    for n in range(len(scores)):
        if n == 0 or scores[n] != scores[n - 1]:
            rank += 1
        out.append(rank)
    return out^


def o_rank(scores: List[Int], start: Int) -> List[Int]:
    var out = List[Int]()
    for i in range(len(scores)):
        out.append(i + start)
    return out^


def f_rank(scores: List[Int], start: Int) -> List[Float64]:
    var out = List[Float64]()
    var n = 0
    while n < len(scores):
        var end = n
        while end + 1 < len(scores) and scores[end + 1] == scores[n]:
            end += 1
        for _ in range(n, end + 1):
            out.append(Float64(n + end) / 2 + Float64(start))
        n = end + 1
    return out^


def pad3(v: Int) -> String:
    var s = String(v)
    while s.byte_length() < 3:
        s = " " + s
    return s


def main() raises:
    var scores: List[Int] = [44, 42, 42, 41, 41, 41, 39]
    var names: List[String] = [
        "Solomon", "Jason", "Errol", "Garry", "Bernard", "Barry", "Stephen"
    ]

    print("\nScores to be ranked (best first):")
    for i in range(len(scores)):
        print("        " + String(scores[i]) + " " + names[i])

    var ranker_names: List[String] = ["scRank", "mcRank", "dRank", "oRank", "fRank"]
    for r in range(5):
        print("\n" + ranker_names[r] + ":")
        var ranks: List[Int]
        if r == 0:
            ranks = sc_rank(scores, 1)
        elif r == 1:
            ranks = mc_rank(scores, 1)
        elif r == 2:
            ranks = d_rank(scores, 1)
        elif r == 3:
            ranks = o_rank(scores, 1)
        else:
            ranks = List[Int]()
        var f_ranks = f_rank(scores, 1)
        for i in range(len(scores)):
            var label: String
            if r == 4:
                label = "  " + String(f_ranks[i])
            else:
                label = "  " + pad3(ranks[i])
            print(label + ", [" + String(scores[i]) + ", '" + names[i] + "']")
