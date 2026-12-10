# Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to a fixed script and the local word list. See ATTRIBUTION.md.

# Interactive game, run with a fixed script so the output is the same every time: the players'
# line and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
const START_WORD = "boat"
const SCRIPTED_INPUT = ["alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"]
const script_pos = Ref(0)

# Stand-in for readline(): print the prompt and the next scripted line.
function askprompt(prompt)
    script_pos[] += 1
    line = SCRIPTED_INPUT[script_pos[]]
    println(prompt, line)
    return line
end

isoneless(nw, ow) = any(i -> nw == ow[begin:i-1] * ow[i+1:end], eachindex(ow))
isonemore(nw, ow) = isoneless(ow, nw)
isonechanged(x, y) = length(x) == length(y) && count(i -> x[i] != y[i], eachindex(y)) == 1

function capitalize(s)
    return uppercase(first(s, 1)) * lowercase(s[2:end])
end

function getplayers()
    names = strip(askprompt("Space separated list of contestants (leave empty for single player): "))
    isempty(names) && return ["User"]
    return [capitalize(n) for n in split(names)]
end

function iswordiff(wordiffs, word, dic, comment = true)
    if !(word in dic)
        comment && println("That word is not in my dictionary")
        return false
    end
    if word in wordiffs
        comment && println("That word was already used.")
        return false
    end
    prev = wordiffs[end]
    if length(word) < length(prev)
        ans = isoneless(word, prev)
        !ans && comment && println("Word is not derived by removal of one letter.")
        return ans
    elseif length(word) > length(prev)
        diff = zeros(Int, 26)
        for c in word
            diff[c - 'a' + 1] += 1
        end
        for c in prev
            diff[c - 'a' + 1] -= 1
        end
        if sum(d for d in diff if d > 0) != 1
            comment && println("More than one character insertion difference.")
            return false
        end
        ans = isonemore(word, prev)
        !ans && comment && println("Word is not derived by insertion of one letter.")
        return ans
    end
    ans = isonechanged(word, prev)
    !ans && comment && println("More or less than exactly one character changed.")
    return ans
end

# Valid alternative words, in alphabetical order, at most `limit` of them.
function couldhavegot(wordiffs, dic, limit = 10)
    found = sort!([w for w in dic if !(w in wordiffs) && iswordiff(wordiffs, w, dic, false)])
    return found[1:min(limit, length(found))]
end

function wordiff(dictfile = "rsc/words.txt")
    println("--- WELCOME TO WORDIFF ---")
    println("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.")
    println("Example: CAT -> COAT -> BOAT -> BOT")
    println("-" ^ 26)

    println("Initializing dictionary...")
    dic = Set{String}()
    for line in eachline(dictfile)
        w = lowercase(strip(line))
        occursin(r"^[a-z]{3,}$", w) && push!(dic, w)
    end
    if isempty(dic)
        println("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.")
        return
    end

    # The start word must be three or four letters long
    (START_WORD in dic && length(START_WORD) in (3, 4)) || error("bad start word")
    wordiffs = [START_WORD]

    players = getplayers()
    println("\nStarting word: ", START_WORD)

    turn = 0
    while true
        name = players[turn % length(players) + 1]
        turn += 1
        word = lowercase(strip(askprompt("$name ($(wordiffs[end])): ")))
        if iswordiff(wordiffs, word, dic)
            push!(wordiffs, word)
        else
            println("\nGAME OVER $(name)!")
            suggestions = couldhavegot(wordiffs, dic)
            isempty(suggestions) || println("You could have used: ", join(suggestions, ", "))
            break
        end
    end
end

wordiff()
