// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (the Rosetta Code Kotlin solution implements a different algorithm). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
import kotlin.math.pow

const val MAXN = 7

// All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
fun permute(s: String, used: BooleanArray, cur: StringBuilder, out: MutableList<String>) {
    if (cur.length == s.length) {
        out.add(cur.toString())
        return
    }
    for (i in s.indices) {
        if (used[i]) continue
        used[i] = true
        cur.append(s[i])
        permute(s, used, cur, out)
        cur.setLength(cur.length - 1)
        used[i] = false
    }
}

fun permutations(s: String): MutableList<String> {
    val out = mutableListOf<String>()
    permute(s, BooleanArray(s.length), StringBuilder(), out)
    return out
}

fun allChars(n: Int): String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".substring(0, n)

fun check(sp: String, allperms: List<String>) {
    for (p in allperms) check(p in sp) { "Not every permutation is in the superpermutation" }
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
fun sPerm0(n: Int): String {
    val allperms = permutations(allChars(n))
    var sp = allperms[0]
    val tofind = allperms.drop(1).toMutableSet()
    while (tofind.isNotEmpty()) {
        var done = false
        var skip = 1
        while (skip < n && !done) {
            val tail = sp.substring(sp.length - n).substring(0, skip)
            for (trialAdd in permutations(tail)) {
                val trialPerm = (sp + trialAdd).substring(sp.length + trialAdd.length - n)
                if (trialPerm in tofind) {
                    sp += trialAdd
                    tofind.remove(trialPerm)
                    done = true
                    break
                }
            }
            skip++
        }
        check(done) { "no progress" }
    }
    check(sp, allperms)
    return sp
}

// Concatenate all perms, last to first, if not already part of the concatenation.
fun sPerm1(n: Int): String {
    val allperms = permutations(allChars(n)).sorted()
    val sp = StringBuilder()
    for (i in allperms.indices.reversed())
        if (sp.indexOf(allperms[i]) < 0) sp.append(allperms[i])
    check(sp.toString(), allperms)
    return sp.toString()
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
fun sPerm2(n: Int): String {
    val allperms = permutations(allChars(n)).sorted()
    val sp = StringBuilder()
    var lo = 0
    var hi = allperms.size // perms[lo, hi) remain
    while (lo < hi) {
        val a = allperms[lo++]
        if (sp.indexOf(a) < 0) sp.append(a)
        if (lo < hi) {
            val b = allperms[--hi]
            if (sp.indexOf(b) < 0) sp.append(b)
        }
    }
    check(sp.toString(), allperms)
    return sp.toString()
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
fun sPerm3(n: Int, sign: Int): String {
    val allperms = permutations(allChars(n)).sorted()
    val perms = allperms.toMutableList()
    val sp = StringBuilder()
    while (perms.isNotEmpty()) {
        val lastn = if (sp.length < n) sp.toString() else sp.substring(sp.length - n)
        var best = 0
        var bestVal = Int.MIN_VALUE
        for (i in perms.indices) {
            val p = perms[i]
            var score = 0
            for (j in 0 until minOf(p.length, lastn.length)) if (p[j] == lastn[j]) score++
            if (sign * score > bestVal) { bestVal = sign * score; best = i }
        }
        val nxt = perms.removeAt(best)
        if (sp.indexOf(nxt) < 0) sp.append(nxt)
    }
    check(sp.toString(), allperms)
    return sp.toString()
}

fun sPerm3Max(n: Int) = sPerm3(n, 1)
fun sPerm3Min(n: Int) = sPerm3(n, -1)

class Algo(val name: String, val doc: String, val func: (Int) -> String)

fun main() {
    val algos = listOf(
        Algo("s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", ::sPerm0),
        Algo("s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", ::sPerm1),
        Algo("s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", ::sPerm2),
        Algo("s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", ::sPerm3Max),
        Algo("s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", ::sPerm3Min))
    val longest = LongArray(MAXN + 1)
    var f = 1L
    for (n in 0..MAXN) {
        if (n > 0) f *= n
        longest[n] = f * n
    }

    println("Generate a short Superpermutation of n characters A... as a string using various algorithms.")
    val weights = mutableMapOf<String, Double>()
    val runtimes = mutableMapOf<String, Double>()
    for (a in algos) {
        println("\n###\n### ${a.name}\n###")
        println("\n${a.doc}\n")
        var weight = 1.0
        var runtime = 0.0
        for (n in 1..MAXN) {
            val start = System.nanoTime()
            val len = a.func(n).length
            runtime += (System.nanoTime() - start) / 1e9
            val r = len.toDouble() / longest[n].toDouble()
            val wt = r * r
            println("  For N=%d: SP length %5d Max: %5d Weight: %5.2f".format(n, len, longest[n], wt))
            weight *= wt
        }
        weight = 1.0 / weight.pow(1.0 / MAXN)
        println("%29s Overall Weight: %5.2f".format("", weight))
        weights[a.name] = weight
        System.err.println("  %s: %.1f seconds".format(a.name, runtime))
        runtimes[a.name] = runtime
    }

    println("\n###\n### Algorithms ordered by shortest superpermutations first\n###")
    for (a in algos.sortedByDescending { weights[it.name]!! })
        println("%12s (%.3f)".format(a.name, weights[a.name]))

    System.err.println("\n###\n### Algorithms ordered by shortest runtime first\n###")
    for (a in algos.sortedBy { runtimes[it.name]!! })
        System.err.println("%12s (%.3f)".format(a.name, runtimes[a.name]))
}
