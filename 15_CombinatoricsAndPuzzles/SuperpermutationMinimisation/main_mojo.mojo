# Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no printf-style formatter, so the fixed-decimal numbers are formatted by hand.
# Timings go to stderr, as in the Python version (D18).

from std.collections import Set
from std.math import pow
from std.sys import stderr
from std.time import perf_counter_ns

comptime MAXN = 7


def fixed(x: Float64, d: Int) -> String:
    var scale = 1
    for _ in range(d):
        scale *= 10
    var v = Int(x * Float64(scale) + 0.5)
    var ip = v // scale
    var fp = v % scale
    var f = String(fp)
    while f.byte_length() < d:
        f = "0" + f
    return String(ip) + "." + f


def pad(s: String, w: Int) -> String:
    var r = s
    while r.byte_length() < w:
        r = " " + r
    return r


def next_perm(mut a: List[Int]) -> Bool:
    var i = len(a) - 2
    while i >= 0 and a[i] >= a[i + 1]:
        i -= 1
    if i < 0:
        return False
    var j = len(a) - 1
    while a[j] <= a[i]:
        j -= 1
    var t = a[i]
    a[i] = a[j]
    a[j] = t
    var lo = i + 1
    var hi = len(a) - 1
    while lo < hi:
        var u = a[lo]
        a[lo] = a[hi]
        a[hi] = u
        lo += 1
        hi -= 1
    return True


# All permutations of the characters of s, in itertools.permutations order.
def permutations(s: String) -> List[String]:
    var b = s.as_bytes()
    var idx = List[Int]()
    for i in range(len(b)):
        idx.append(i)
    var out = List[String]()
    while True:
        var bytes = List[UInt8]()
        for k in idx:
            bytes.append(b[k])
        out.append(String(unsafe_from_utf8=bytes))
        if not next_perm(idx):
            break
    return out^


def allchars(n: Int) -> String:
    var bytes = List[UInt8]()
    for i in range(n):
        bytes.append(UInt8(65 + i))
    return String(unsafe_from_utf8=bytes)


def last_n(s: String, n: Int) -> String:
    var L = s.byte_length()
    if L <= n:
        return s
    var r = String(s[byte=L - n : L])
    return r^


def s_perm0(n: Int) -> String:
    var allperms = permutations(allchars(n))
    var sp = allperms[0]
    var tofind = Set[String]()
    for i in range(1, len(allperms)):
        tofind.add(allperms[i])
    while len(tofind) > 0:
        var found = False
        for skip in range(1, n):
            var tail = last_n(sp, n)
            var head = String(tail[byte=0:skip])
            var trials = permutations(head)
            for trial_add in trials:
                var trial_perm = last_n(sp + trial_add, n)
                if trial_perm in tofind:
                    sp += trial_add
                    tofind.discard(trial_perm)
                    found = True
                    break
            if found:
                break
    return sp^


def s_perm1(n: Int) -> String:
    var perms = permutations(allchars(n))
    var sp = String("")
    while len(perms) > 0:
        var nxt = perms.pop()
        if sp.find(nxt) < 0:
            sp += nxt
    return sp^


def s_perm2(n: Int) -> String:
    var perms = permutations(allchars(n))
    var sp = String("")
    while len(perms) > 0:
        var nxt = perms.pop(0)
        if sp.find(nxt) < 0:
            sp += nxt
        if len(perms) > 0:
            nxt = perms.pop()
            if sp.find(nxt) < 0:
                sp += nxt
    return sp^


def score(pm: String, lastn: String) -> Int:
    var a = pm.as_bytes()
    var b = lastn.as_bytes()
    var m = len(a)
    if len(b) < m:
        m = len(b)
    var c = 0
    for i in range(m):
        if a[i] == b[i]:
            c += 1
    return c


def s_perm3(n: Int, want_max: Bool) -> String:
    var perms = permutations(allchars(n))
    var sp = String("")
    while len(perms) > 0:
        var lastn = last_n(sp, n)
        var best = 0
        var best_score = score(perms[0], lastn)
        for i in range(1, len(perms)):
            var s = score(perms[i], lastn)
            if (want_max and s > best_score) or (not want_max and s < best_score):
                best = i
                best_score = s
        var nxt = perms.pop(best)
        if sp.find(nxt) < 0:
            sp += nxt
    return sp^


def run(name: String, n: Int) -> String:
    if name == "s_perm0":
        return s_perm0(n)
    if name == "s_perm1":
        return s_perm1(n)
    if name == "s_perm2":
        return s_perm2(n)
    if name == "s_perm3_max":
        return s_perm3(n, True)
    return s_perm3(n, False)


def main() raises:
    var names: List[String] = ["s_perm0", "s_perm1", "s_perm2", "s_perm3_max", "s_perm3_min"]
    var docs: List[String] = [
        "\nUses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars\n",
        "\nUses algorithm of concatenating all perms in order if not already part\nof concatenation.\n",
        "\nUses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.\n",
        "\nUses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...\n",
        "\nUses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...\n",
    ]
    var longest = List[Int]()
    var f = 1
    for n in range(MAXN + 1):
        if n > 0:
            f *= n
        longest.append(f * n)
    var weights = List[Float64]()
    var runtimes = List[Float64]()
    print("Generate a short Superpermutation of n characters A... as a string using various algorithms.")
    for a in range(len(names)):
        print("\n###\n### " + names[a] + "\n###")
        print(docs[a])
        var weight = 1.0
        var runtime = 0.0
        for n in range(1, MAXN + 1):
            var t0 = perf_counter_ns()
            var sp = run(names[a], n)
            runtime += Float64(perf_counter_ns() - t0) / 1e9
            var lensp = sp.byte_length()
            var r = Float64(lensp) / Float64(longest[n])
            var wt = r * r
            print(
                "  For N=" + String(n) + ": SP length " + pad(String(lensp), 5)
                + " Max: " + pad(String(longest[n]), 5) + " Weight: " + pad(fixed(wt, 2), 5)
            )
            weight *= wt
        weight = pow(weight, 1.0 / Float64(MAXN))
        weight = 1.0 / weight
        weights.append(weight)
        print(pad("", 29) + " Overall Weight: " + pad(fixed(weight, 2), 5))
        runtimes.append(runtime)
        print("  " + names[a] + ": " + fixed(runtime, 1) + " seconds", file=stderr)

    print("\n###\n### Algorithms ordered by shortest superpermutations first\n###")
    var order = List[Int]()
    for i in range(len(names)):
        order.append(i)
    # stable insertion sort, descending weight
    for i in range(1, len(order)):
        var k = order[i]
        var j = i - 1
        while j >= 0 and weights[order[j]] < weights[k]:
            order[j + 1] = order[j]
            j -= 1
        order[j + 1] = k
    for i in order:
        print(pad(names[i], 12) + " (" + fixed(weights[i], 3) + ")")

    print("\n###\n### Algorithms ordered by shortest runtime first\n###", file=stderr)
    var order2 = List[Int]()
    for i in range(len(names)):
        order2.append(i)
    for i in range(1, len(order2)):
        var k = order2[i]
        var j = i - 1
        while j >= 0 and runtimes[order2[j]] > runtimes[k]:
            order2[j + 1] = order2[j]
            j -= 1
        order2[j + 1] = k
    for i in order2:
        print(pad(names[i], 12) + " (" + fixed(runtimes[i], 3) + ")", file=stderr)
