# Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changes: a Dict of counts replaces the Multisets package (standard library only), words split on single spaces and a
# word longer than one letter gives its bigrams, reads rsc/tasklist_sorenson.txt, prints with six decimals (as main_py).
using Printf

""" convert a phrase into a count of bigram tokens of its words """
function tokenizetext(txt)
    tokens = Dict{String,Int}()
    words = split(lowercase(txt), " ")
    for w in words
        a = collect(w)
        if length(a) == 1
            tokens[w] = get(tokens, w, 0) + 1
        else
            for i in 1:length(a)-1
                k = String(a[i:i+1])
                tokens[k] = get(tokens, k, 0) + 1
            end
        end
    end
    return tokens
end

""" Sorenson-Dice similarity of multisets """
function sorenson_dice(text1, text2)
    bc1, bc2 = tokenizetext(text1), tokenizetext(text2)
    inter = sum(min(n, get(bc2, k, 0)) for (k, n) in bc1; init = 0)
    return 2 * inter / (sum(values(bc1)) + sum(values(bc2)))
end

const alltasks = split(read("rsc/tasklist_sorenson.txt", String), "\n")

# run tests
for test in ["Primordial primes", "Sunkist-Giuliani formula",
                 "Sieve of Euripides", "Chowder numbers"]
    taskvalues = sort!([(sorenson_dice(test, t), String(t)) for t in alltasks], rev = true)
    println("\n$test:")
    for (val, task) in taskvalues[begin:begin+4]
        println("  ", @sprintf("%.6f", val), "  ", task)
    end
end
