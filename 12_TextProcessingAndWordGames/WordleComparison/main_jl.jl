# Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const names = ["gray", "amber", "green"]

# 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
function wordle(answer, guess)
    n = length(guess)
    length(answer) != n && error("The words must be of the same length.")
    answervector, g, result = collect(answer), collect(guess), zeros(Int, n)
    for i in 1:n
        if g[i] == answervector[i]
            answervector[i] = '\0'
            result[i] = 2
        end
    end
    for i in 1:n
        result[i] == 2 && continue
        ix = findfirst(isequal(g[i]), answervector)
        if ix !== nothing
            answervector[ix] = '\0'
            result[i] = 1
        end
    end
    return result
end

function wordle_report(target, guess)
    length(target) != 5 && return "$target: Expected 5 character target."
    length(guess) != 5 && return "$guess: Expected 5 character guess."
    scores = wordle(target, guess)
    return "$target -> $guess -> $scores -> " * join([names[s + 1] for s in scores], " ")
end

const testpairs = [
    ("ALLOW", "LOLLY"), ("CHANT", "LATTE"), ("ROBIN", "ALERT"),
    ("ROBIN", "SONIC"), ("ROBIN", "ROBIN"), ("BULLY", "LOLLY"),
    ("ADAPT", "SÅLÅD"), ("Ukraine", "Ukraíne"), ("BBAAB", "BBBBBAA"),
    ("BBAABBB", "AABBBAA"),
]
println("Target -> Guess -> Scores\n")
for (target, guess) in testpairs
    println(wordle_report(target, guess))
end
