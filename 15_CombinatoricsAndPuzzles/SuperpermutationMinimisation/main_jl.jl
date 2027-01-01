# Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
# Transliterated from main_py.py (the Rosetta Code Julia solution implements a different algorithm). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D102): the run times go to stderr, as in the other languages.
using Printf

const MAXN = 7

# All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
function permutations(s::String)
    out = String[]
    used = fill(false, length(s))
    function rec(cur::String)
        if length(cur) == length(s)
            push!(out, cur)
            return
        end
        for i in 1:length(s)
            used[i] && continue
            used[i] = true
            rec(cur * s[i])
            used[i] = false
        end
    end
    rec("")
    return out
end

all_chars(n) = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"[1:n]

function check(sp, allperms)
    for p in allperms
        occursin(p, sp) || error("Not every permutation is in the superpermutation")
    end
end

# Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
function s_perm0(n)
    allperms = permutations(all_chars(n))
    sp = allperms[1]
    tofind = Set(allperms[2:end])
    while !isempty(tofind)
        done = false
        skip = 1
        while skip < n && !done
            tail = sp[end-n+1:end][1:skip]
            for trial_add in permutations(tail)
                trial_perm = (sp * trial_add)[end-n+1:end]
                if trial_perm in tofind
                    sp *= trial_add
                    delete!(tofind, trial_perm)
                    done = true
                    break
                end
            end
            skip += 1
        end
        done || error("no progress")
    end
    check(sp, allperms)
    return sp
end

# Concatenate all perms, last to first, if not already part of the concatenation.
function s_perm1(n)
    allperms = sort(permutations(all_chars(n)))
    sp = ""
    for p in reverse(allperms)
        occursin(p, sp) || (sp *= p)
    end
    check(sp, allperms)
    return sp
end

# Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
function s_perm2(n)
    allperms = sort(permutations(all_chars(n)))
    sp = ""
    lo, hi = 1, length(allperms)   # allperms[lo:hi] remain
    while lo <= hi
        a = allperms[lo]
        lo += 1
        occursin(a, sp) || (sp *= a)
        if lo <= hi
            b = allperms[hi]
            hi -= 1
            occursin(b, sp) || (sp *= b)
        end
    end
    check(sp, allperms)
    return sp
end

# First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
function s_perm3(n, sign)
    allperms = sort(permutations(all_chars(n)))
    perms = copy(allperms)
    sp = ""
    while !isempty(perms)
        lastn = length(sp) < n ? sp : sp[end-n+1:end]
        best = 1
        best_val = typemin(Int)
        for (i, p) in enumerate(perms)
            score = 0
            for j in 1:min(length(p), length(lastn))
                score += p[j] == lastn[j]
            end
            if sign * score > best_val
                best_val = sign * score
                best = i
            end
        end
        nxt = popat!(perms, best)
        occursin(nxt, sp) || (sp *= nxt)
    end
    check(sp, allperms)
    return sp
end

s_perm3_max(n) = s_perm3(n, 1)
s_perm3_min(n) = s_perm3(n, -1)

function main()
    algos = [
        ("s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", s_perm0),
        ("s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", s_perm1),
        ("s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", s_perm2),
        ("s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", s_perm3_max),
        ("s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", s_perm3_min),
    ]
    longest = [factorial(n) * n for n in 0:MAXN]

    println("Generate a short Superpermutation of n characters A... as a string using various algorithms.")
    weights = Tuple{String,Float64}[]
    runtimes = Tuple{String,Float64}[]
    for (name, doc, func) in algos
        println("\n###\n### ", name, "\n###")
        println("\n", doc, "\n")
        weight = 1.0
        runtime = 0.0
        for n in 1:MAXN
            start = time_ns()
            len = length(func(n))
            runtime += (time_ns() - start) / 1e9
            r = len / longest[n+1]
            wt = r * r
            @printf("  For N=%d: SP length %5d Max: %5d Weight: %5.2f\n", n, len, longest[n+1], wt)
            weight *= wt
        end
        weight = 1.0 / weight^(1 / MAXN)
        @printf("%29s Overall Weight: %5.2f\n", "", weight)
        push!(weights, (name, weight))
        @printf(stderr, "  %s: %.1f seconds\n", name, runtime)
        push!(runtimes, (name, runtime))
    end

    println("\n###\n### Algorithms ordered by shortest superpermutations first\n###")
    sort!(weights, by = x -> x[2], rev = true)
    for (name, w) in weights
        @printf("%12s (%.3f)\n", name, w)
    end

    println(stderr, "\n###\n### Algorithms ordered by shortest runtime first\n###")
    sort!(runtimes, by = x -> x[2])
    for (name, t) in runtimes
        @printf(stderr, "%12s (%.3f)\n", name, t)
    end
end

main()
